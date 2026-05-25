-- Pet Sitter Vault — video storage bucket
-- Run this in Supabase SQL Editor (after schema.sql)

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'vault-videos',
  'vault-videos',
  true,
  52428800,
  array['video/mp4', 'video/webm', 'video/quicktime', 'video/x-msvideo', 'video/mpeg']
)
on conflict (id) do update set
  public = true,
  file_size_limit = 52428800,
  allowed_mime_types = array['video/mp4', 'video/webm', 'video/quicktime', 'video/x-msvideo', 'video/mpeg'];

-- Owners upload into their own folder (user id = first folder name)
create policy "vault_videos_owner_upload"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'vault-videos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "vault_videos_owner_update"
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'vault-videos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "vault_videos_owner_delete"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'vault-videos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- Anyone with the sitter link can watch (public read)
create policy "vault_videos_public_read"
  on storage.objects for select
  to public
  using (bucket_id = 'vault-videos');
