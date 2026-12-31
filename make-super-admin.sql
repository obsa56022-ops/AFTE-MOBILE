-- Run this only after creating the same user in Supabase Authentication.
INSERT INTO public.admin_users (id, full_name, role, active)
VALUES (
  '47f70a64-e1b3-47d6-baa6-1fe913ba0ba8',
  'AFTE Administrator',
  'super_admin',
  true
)
ON CONFLICT (id) DO UPDATE
SET full_name = EXCLUDED.full_name,
    role = EXCLUDED.role,
    active = EXCLUDED.active;
