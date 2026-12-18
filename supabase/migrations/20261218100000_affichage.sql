-- Suivi des campagnes d'affichage (18/12/2026, demande de Mathieu) : les
-- reservations de creneaux chez l'afficheur (Cityz) se suivaient par mail.
-- Cle affichage d'app_data : une liste de campagnes, fusionnee par id.
-- Ecriture ouverte a tout membre, comme les autres cles non reservees.
alter table public.app_data drop constraint app_data_key_allowlist;
alter table public.app_data add constraint app_data_key_allowlist
  check (key = ANY (ARRAY['concerts','taskstates','process','tkcols','tktasks','rsposts','budget_templates','style_adjustments','regles_salles','concert_media','concert_tasks','artist_photos','city_groups','rappels','affichage']::text[]));

alter policy app_data_insert_team on public.app_data
  with check (is_team_member()
    and key = ANY (ARRAY['concerts','taskstates','process','tkcols','tktasks','rsposts','budget_templates','style_adjustments','regles_salles','concert_media','concert_tasks','artist_photos','city_groups','rappels','affichage']::text[])
    and (key <> ALL (ARRAY['process','budget_templates','style_adjustments','regles_salles']::text[]) or is_team_admin()));

alter policy app_data_update_team on public.app_data
  with check (is_team_member()
    and key = ANY (ARRAY['concerts','taskstates','process','tkcols','tktasks','rsposts','budget_templates','style_adjustments','regles_salles','concert_media','concert_tasks','artist_photos','city_groups','rappels','affichage']::text[])
    and (key <> ALL (ARRAY['process','budget_templates','style_adjustments','regles_salles']::text[]) or is_team_admin()));

-- Pre-remplie : la synchro temps reel n'ecoute que les UPDATE.
insert into public.app_data (key, value) values ('affichage', '[]')
on conflict (key) do nothing;
