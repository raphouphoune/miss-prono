-- Publish the official Miss France 2027 Top 12 and final Top 5, then score
-- every submitted prediction using the scoring_rules already configured.
do $$
declare
  target_edition_id uuid;
  matched_top12 integer;
  matched_finalists integer;
  scoring_rule_count integer;
  recalculated_predictions integer;
begin
  select edition.id into target_edition_id
  from public.editions as edition
  where edition.slug = 'miss-france-2027'
    and edition.status in ('live', 'completed')
    and edition.predictions_deadline <= now();

  if target_edition_id is null then
    raise exception 'Miss France 2027 must be live or completed and past its prediction deadline';
  end if;

  if exists (
    select 1 from public.ceremony_events as event
    where event.edition_id = target_edition_id
      and event.status = 'published'
      and event.candidate_id is not null
  ) or exists (
    select 1 from public.results as result
    where result.edition_id = target_edition_id and result.published
  ) then
    raise exception 'Published ceremony events or results already exist; refusing to overwrite them';
  end if;

  with top12(slug) as (values
    ('margot-ferre-bernard'),
    ('ophelie-vitalbo'),
    ('juliette-gauthier'),
    ('pauline-gourlez'),
    ('shana-mendes'),
    ('sandra-justine'),
    ('camilla-alash'),
    ('emma-ninot'),
    ('naila-parotte'),
    ('lina-berthelier'),
    ('may-haoues'),
    ('julia-grid-costantino')
  )
  select count(*) into matched_top12
  from top12
  join public.candidates as candidate on candidate.slug = top12.slug
  where candidate.edition_id = target_edition_id;

  if matched_top12 <> 12 then
    raise exception 'Could not match all 12 supplied candidates to the edition';
  end if;

  with finalists(slug) as (values
    ('shana-mendes'),
    ('may-haoues'),
    ('margot-ferre-bernard'),
    ('camilla-alash'),
    ('ophelie-vitalbo')
  )
  select count(*) into matched_finalists
  from finalists
  join public.candidates as candidate on candidate.slug = finalists.slug
  where candidate.edition_id = target_edition_id;

  if matched_finalists <> 5 then
    raise exception 'Could not match all five official finalists to the edition';
  end if;

  select count(*) into scoring_rule_count
  from public.scoring_rules as rule
  where rule.edition_id = target_edition_id;
  if scoring_rule_count <> 12 then
    raise exception 'Expected all 12 scoring rules to be configured before calculating scores';
  end if;

  with top12(slug) as (values
    ('margot-ferre-bernard'),
    ('ophelie-vitalbo'),
    ('juliette-gauthier'),
    ('pauline-gourlez'),
    ('shana-mendes'),
    ('sandra-justine'),
    ('camilla-alash'),
    ('emma-ninot'),
    ('naila-parotte'),
    ('lina-berthelier'),
    ('may-haoues'),
    ('julia-grid-costantino')
  )
  insert into public.ceremony_events
    (edition_id, stage, title, body, status, published_at, candidate_id)
  select target_edition_id, 'semi_finalists', candidate.name || ' rejoint le Top 12',
    'Miss ' || candidate.region || ' fait partie des 12 demi-finalistes de Miss France 2027.',
    'published', now(), candidate.id
  from top12
  join public.candidates as candidate on candidate.slug = top12.slug
  where candidate.edition_id = target_edition_id;

  with finalists(slug) as (values
    ('shana-mendes'),
    ('may-haoues'),
    ('margot-ferre-bernard'),
    ('camilla-alash'),
    ('ophelie-vitalbo')
  )
  insert into public.ceremony_events
    (edition_id, stage, title, body, status, published_at, candidate_id)
  select target_edition_id, 'finalists', candidate.name || ' rejoint les cinq finalistes',
    'Miss ' || candidate.region || ' fait partie des cinq dernières candidates en lice.',
    'published', now(), candidate.id
  from finalists
  join public.candidates as candidate on candidate.slug = finalists.slug
  where candidate.edition_id = target_edition_id;

  with final_places(slug, final_rank) as (values
    ('shana-mendes', 1),
    ('may-haoues', 2),
    ('margot-ferre-bernard', 3),
    ('camilla-alash', 4),
    ('ophelie-vitalbo', 5)
  ), official_places as (
    select candidate.id as candidate_id, candidate.name, candidate.region, final_places.final_rank
    from final_places
    join public.candidates as candidate on candidate.slug = final_places.slug
    where candidate.edition_id = target_edition_id
  )
  insert into public.results (edition_id, candidate_id, final_rank, published)
  select target_edition_id, official_places.candidate_id, official_places.final_rank, true
  from official_places;

  with final_places(slug, final_rank) as (values
    ('shana-mendes', 1),
    ('may-haoues', 2),
    ('margot-ferre-bernard', 3),
    ('camilla-alash', 4),
    ('ophelie-vitalbo', 5)
  ), official_places as (
    select candidate.id as candidate_id, candidate.name, candidate.region, final_places.final_rank
    from final_places
    join public.candidates as candidate on candidate.slug = final_places.slug
    where candidate.edition_id = target_edition_id
  )
  insert into public.ceremony_events
    (edition_id, stage, title, body, status, published_at, candidate_id, official_rank)
  select target_edition_id,
    case when official_places.final_rank = 1 then 'winner' else 'placement' end,
    case official_places.final_rank
      when 1 then official_places.name || ' est Miss France 2027 !'
      when 2 then official_places.name || ' est première dauphine'
      when 3 then official_places.name || ' est deuxième dauphine'
      when 4 then official_places.name || ' est troisième dauphine'
      else official_places.name || ' est quatrième dauphine'
    end,
    case when official_places.final_rank = 1
      then 'Miss ' || official_places.region || ' remporte le titre de Miss France 2027.'
      else 'Miss ' || official_places.region || ' termine ' || case official_places.final_rank
        when 2 then 'première dauphine'
        when 3 then 'deuxième dauphine'
        when 4 then 'troisième dauphine'
        else 'quatrième dauphine'
      end || ' de Miss France 2027.'
    end,
    'published', now(), official_places.candidate_id, official_places.final_rank
  from official_places;

  recalculated_predictions := public.recalculate_live_scores(target_edition_id);
  raise notice 'Publié : 12 demi-finalistes, 5 finalistes et 5 places officielles. Scores recalculés pour % pronostics confirmés.', recalculated_predictions;
end;
$$;
