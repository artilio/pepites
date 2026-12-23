create table if not exists private.news(id int primary key, at timestamptz not null, data jsonb not null);
create or replace function public.music_news() returns jsonb language plpgsql security definer set search_path = '' as $f$
declare f record; r extensions.http_response; c record; items jsonb := '[]'; it text; n int;
begin
  if not private.is_member() then return '[]'; end if;
  select * into c from private.news where id = 1;
  if c.at > now() - interval '3 hours' or not pg_try_advisory_xact_lock(7701) then return coalesce(c.data, '[]'); end if;
  perform extensions.http_set_curlopt('CURLOPT_TIMEOUT_MS', '3500');
  for f in select * from (values ('RFI Musique','https://www.rfi.fr/fr/musique/rss',false),('BellaNaija','https://www.bellanaija.com/category/music/feed/',false),('The Native','https://www.thenativemag.com/feed',false)) v(s,u,filtre) loop
    begin
      r := extensions.http_get(f.u::varchar); n := 0;
      if r.status <> 200 then continue; end if;
      for it in select m[1] from regexp_matches(r.content, '<item[^>]*?>(.*?)</item>', 'g') m loop
        exit when n >= 10;
        continue when f.filtre and it !~* '<category>[^/]*(musique|rap|music|song|album|afrobeats)';
        items := items || jsonb_build_object('s', f.s, 't', left(substring(it from '<title>(.*?)</title>'), 300), 'l', left(btrim(substring(it from '<link>(.*?)</link>')), 500), 'd', substring(it from '<pubDate>(.*?)</pubDate>'), 'i', left(coalesce(substring(it from '(?:media:content|media:thumbnail|enclosure)[^>]*?url="(https://[^"]+)"'), substring(it from '<img[^>]*?src="(https://[^"]+)"'), ''), 600));
        n := n + 1;
      end loop;
    exception when others then null; end;
  end loop;
  if jsonb_array_length(items) = 0 then return coalesce(c.data, '[]'); end if;
  insert into private.news values (1, now(), items) on conflict (id) do update set at = excluded.at, data = excluded.data;
  return items;
end $f$;
revoke all on function public.music_news() from public, anon;
grant execute on function public.music_news() to authenticated;
revoke all on private.news from public, anon, authenticated;
