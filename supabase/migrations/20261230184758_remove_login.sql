-- Remove login: anyone with the app can read and edit the shared plan and list.
-- `authenticated` is kept alongside `anon` so phones still holding an old session keep working.
drop policy "members manage picks" on public.picks;
drop policy "members manage list items" on public.list_items;
drop policy "members manage section overrides" on public.section_overrides;

create policy "anyone manages picks" on public.picks
  for all to anon, authenticated using (true) with check (true);
create policy "anyone manages list items" on public.list_items
  for all to anon, authenticated using (true) with check (true);
create policy "anyone manages section overrides" on public.section_overrides
  for all to anon, authenticated using (true) with check (true);

grant select, insert, update, delete on table public.picks, public.list_items, public.section_overrides to anon;

drop function public.is_member();
drop table public.members;
alter table public.picks drop column picked_by;
alter table public.list_items drop column added_by;
