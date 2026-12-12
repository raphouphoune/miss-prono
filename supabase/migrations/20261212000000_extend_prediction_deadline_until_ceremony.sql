-- Reopen Miss France 2027 predictions for late-arriving players, then lock
-- submissions one minute before the live ceremony begins.
update public.editions
set predictions_deadline = timestamptz '2026-12-12 21:00:00 Europe/Paris'
where slug = 'miss-france-2027'
  and status <> 'draft';

-- Recompute the phase immediately instead of waiting for the next cron tick.
select public.sync_edition_phase();
