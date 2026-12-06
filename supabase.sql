-- 回転すしキッチン・パニック！ みんなのランキング用テーブル
-- Supabase の「SQL Editor」にこのファイルの中身を全部貼って「Run」を押す（1回だけでOK）

create table if not exists public.scores (
  id         bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  day        date not null default ((now() at time zone 'Asia/Tokyo')::date),  -- 日本時間の日付
  name       text not null check (char_length(name) between 1 and 24),
  score      int  not null check (score between 1 and 3000),
  diff       smallint not null check (diff between 0 and 3),        -- 0かんたん 1ふつう 2むずかしい 3鬼
  cat        text not null check (cat in ('1','2','o')),            -- ひとり / ふたり / オンライン
  delivered  int  not null default 0 check (delivered between 0 and 300)
);

create index if not exists scores_day_idx on public.scores (diff, cat, day, score desc);
create index if not exists scores_all_idx on public.scores (diff, cat, score desc);

-- だれでも「読む」「追加する」だけできる。書きかえ・削除はできない
alter table public.scores enable row level security;
drop policy if exists "anyone can read"  on public.scores;
drop policy if exists "anyone can add"   on public.scores;
create policy "anyone can read" on public.scores for select to anon using (true);
create policy "anyone can add"  on public.scores for insert to anon with check (day = ((now() at time zone 'Asia/Tokyo')::date));
grant select, insert on public.scores to anon;
