-- Love Bank Real-Time Upgrade Migration
-- Run this in your Supabase SQL Editor to enable:
-- 1. Realtime streaming on wallets, transactions, savings_goals, and profiles
-- 2. Atomic P2P transfers (transfer_p2p) with row-level locking
-- 3. Atomic savings goal funding (fund_savings_goal)

-- 1) Ensure tables emit Realtime events
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'wallets'
  ) then
    alter publication supabase_realtime add table public.wallets;
  end if;

  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'transactions'
  ) then
    alter publication supabase_realtime add table public.transactions;
  end if;

  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'savings_goals'
  ) then
    alter publication supabase_realtime add table public.savings_goals;
  end if;

  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'profiles'
  ) then
    alter publication supabase_realtime add table public.profiles;
  end if;
end $$;

-- 2) Atomic P2P transfer between two Love Bank users
create or replace function public.transfer_p2p(
  p_recipient_email text,
  p_amount numeric,
  p_note text default ''
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_sender_id uuid := auth.uid();
  v_sender_email text;
  v_recipient_id uuid;
  v_sender_balance numeric;
  v_note text := coalesce(nullif(trim(p_note), ''), 'Love Bank P2P transfer');
begin
  if v_sender_id is null then
    raise exception 'Authentication required';
  end if;

  if p_amount is null or p_amount <= 0 or p_amount > 1000000 then
    raise exception 'Amount must be between ₦1 and ₦1,000,000';
  end if;

  select email into v_sender_email from auth.users where id = v_sender_id;

  select id into v_recipient_id
  from auth.users
  where lower(email) = lower(trim(p_recipient_email))
  limit 1;

  if v_recipient_id is null then
    raise exception 'No Love Bank account found for %', p_recipient_email;
  end if;

  if v_recipient_id = v_sender_id then
    raise exception 'Cannot transfer to your own account';
  end if;

  -- Lock wallets in deterministic order to prevent deadlocks
  perform 1 from public.wallets
  where user_id in (v_sender_id, v_recipient_id)
  order by user_id
  for update;

  select demo_balance into v_sender_balance
  from public.wallets
  where user_id = v_sender_id;

  if v_sender_balance is null then
    raise exception 'Sender wallet not found';
  end if;

  if v_sender_balance < p_amount then
    raise exception 'Insufficient wallet balance';
  end if;

  update public.wallets
  set demo_balance = demo_balance - p_amount
  where user_id = v_sender_id;

  update public.wallets
  set demo_balance = demo_balance + p_amount
  where user_id = v_recipient_id;

  if not found then
    raise exception 'Recipient wallet not found';
  end if;

  insert into public.transactions (user_id, amount, transaction_type, description, status)
  values
    (v_sender_id, p_amount, 'p2p_debit', 'Sent to ' || trim(p_recipient_email) || ' - ' || v_note, 'completed'),
    (v_recipient_id, p_amount, 'p2p_credit', 'Received from ' || coalesce(v_sender_email, 'Love Bank user') || ' - ' || v_note, 'completed');
end;
$$;

revoke all on function public.transfer_p2p(text, numeric, text) from public;
grant execute on function public.transfer_p2p(text, numeric, text) to authenticated;

-- 3) Atomic savings goal funding from wallet
create or replace function public.fund_savings_goal(
  p_goal_id uuid,
  p_amount numeric
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_balance numeric;
  v_goal_name text;
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  if p_amount is null or p_amount <= 0 then
    raise exception 'Amount must be greater than zero';
  end if;

  select demo_balance into v_balance
  from public.wallets
  where user_id = v_user_id
  for update;

  if v_balance is null or v_balance < p_amount then
    raise exception 'Insufficient wallet balance';
  end if;

  update public.savings_goals
  set saved_amount = saved_amount + p_amount
  where id = p_goal_id and user_id = v_user_id
  returning goal_name into v_goal_name;

  if v_goal_name is null then
    raise exception 'Savings goal not found';
  end if;

  update public.wallets
  set demo_balance = demo_balance - p_amount
  where user_id = v_user_id;

  insert into public.transactions (user_id, amount, transaction_type, description, status)
  values (v_user_id, p_amount, 'savings_debit', 'Funded savings goal: ' || v_goal_name, 'completed');
end;
$$;

revoke all on function public.fund_savings_goal(uuid, numeric) from public;
grant execute on function public.fund_savings_goal(uuid, numeric) to authenticated;

-- 4) Create a savings goal
create or replace function public.create_savings_goal(
  p_goal_name text,
  p_target_amount numeric
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  if length(trim(p_goal_name)) < 2 then
    raise exception 'Goal name must contain at least 2 characters';
  end if;

  if p_target_amount is null or p_target_amount <= 0 then
    raise exception 'Target amount must be greater than zero';
  end if;

  insert into public.savings_goals (
    user_id,
    goal_name,
    target_amount,
    saved_amount
  )
  values (v_user_id, trim(p_goal_name), p_target_amount, 0);
end;
$$;

revoke all on function public.create_savings_goal(text, numeric) from public;
grant execute on function public.create_savings_goal(text, numeric) to authenticated;

-- 5) Record demo wallet credits, debits, and external transfers
create or replace function public.record_demo_transaction(
  p_amount numeric,
  p_description text,
  p_type text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_balance numeric;
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  if p_amount is null or p_amount <= 0 or p_amount > 1000000 then
    raise exception 'Amount must be between ₦1 and ₦1,000,000';
  end if;

  if p_type not in ('demo_credit', 'demo_debit') then
    raise exception 'Invalid demo transaction type';
  end if;

  select demo_balance into v_balance
  from public.wallets
  where user_id = v_user_id
  for update;

  if v_balance is null then
    raise exception 'Wallet not found';
  end if;

  if p_type = 'demo_debit' and v_balance < p_amount then
    raise exception 'Insufficient wallet balance';
  end if;

  update public.wallets
  set demo_balance = demo_balance + case
    when p_type = 'demo_credit' then p_amount
    else -p_amount
  end
  where user_id = v_user_id;

  insert into public.transactions (
    user_id,
    amount,
    transaction_type,
    description,
    status
  )
  values (
    v_user_id,
    p_amount,
    p_type,
    coalesce(nullif(trim(p_description), ''), 'Demo transaction'),
    'completed'
  );
end;
$$;

revoke all on function public.record_demo_transaction(numeric, text, text) from public;
grant execute on function public.record_demo_transaction(numeric, text, text) to authenticated;
