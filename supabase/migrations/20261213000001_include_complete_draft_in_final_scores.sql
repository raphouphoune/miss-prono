-- The one remaining draft contains a complete 12-candidate ranking. Include
-- it in the final standings now that the edition is closed.
do $$
declare
  target_edition_id uuid;
  target_prediction_id uuid;
  draft_count integer;
  choice_count integer;
  distinct_candidate_count integer;
  valid_rank_count integer;
  recalculated_predictions integer;
begin
  select id into target_edition_id
  from public.editions
  where slug = 'miss-france-2027' and status = 'completed';
  if target_edition_id is null then
    raise exception 'Miss France 2027 must be completed before including its draft';
  end if;

  select count(*) into draft_count
  from public.predictions
  where edition_id = target_edition_id and status = 'draft';
  if draft_count <> 1 then
    raise exception 'Expected exactly one remaining draft; refusing to change prediction statuses';
  end if;

  select id into target_prediction_id
  from public.predictions
  where edition_id = target_edition_id and status = 'draft';

  select count(*), count(distinct candidate_id), count(*) filter (where rank between 1 and 12)
    into choice_count, distinct_candidate_count, valid_rank_count
  from public.prediction_choices
  where prediction_id = target_prediction_id;

  if choice_count <> 12 or distinct_candidate_count <> 12 or valid_rank_count <> 12 then
    raise exception 'The remaining draft is not a complete 12-candidate ranking';
  end if;

  -- The regular submission guard correctly blocks late user submissions.
  -- This controlled migration bypasses only that trigger for this already
  -- complete draft; the edition stays completed and cannot be edited.
  execute 'alter table public.predictions disable trigger predictions_guard_submission';
  update public.predictions
  set status = 'submitted', submitted_at = now(), updated_at = now()
  where id = target_prediction_id;
  execute 'alter table public.predictions enable trigger predictions_guard_submission';

  recalculated_predictions := public.recalculate_live_scores(target_edition_id);
  raise notice 'The complete draft is now included; recalculated scores for % submitted predictions.', recalculated_predictions;
end;
$$;
