-- Record manual UPI / Cash on Delivery payment tracking on CRM deals.
-- All columns are nullable so existing deals and non-payment deals remain valid.

alter table public.deals
  add column if not exists payment_method text,
  add column if not exists payment_status text,
  add column if not exists payment_reference text,
  add column if not exists payment_confirmed_at timestamptz;

alter table public.deals
  drop constraint if exists deals_payment_method_check,
  add constraint deals_payment_method_check
    check (payment_method is null or payment_method in ('upi', 'cod')),
  drop constraint if exists deals_payment_status_check,
  add constraint deals_payment_status_check
    check (
      payment_status is null
      or payment_status in ('pending', 'paid', 'failed', 'refunded', 'cod_due', 'collected')
    ),
  drop constraint if exists deals_payment_method_status_check,
  add constraint deals_payment_method_status_check
    check (
      (payment_method is null and payment_status is null)
      or (payment_method = 'upi' and (payment_status is null or payment_status in ('pending', 'paid', 'failed', 'refunded')))
      or (payment_method = 'cod' and (payment_status is null or payment_status in ('cod_due', 'collected')))
    );

create index if not exists idx_deals_account_payment_status
  on public.deals (account_id, payment_method, payment_status)
  where payment_method is not null;
