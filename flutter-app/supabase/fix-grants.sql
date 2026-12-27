-- ═══════════════════════════════════════════════════════════════════════
-- Store Car — إصلاح صلاحيات الوصول (مشروع nobivjbyvpzukwcdsbub)
-- الصق هذا المقطع كاملًا في Supabase Dashboard ← SQL Editor ← Run
-- السبب: الجداول موجودة لكن دور anon (المفتاح القابل للنشر) بلا منح،
-- فكل قراءة من التطبيق تفشل بخطأ 42501 permission denied.
-- RLS ما زالت تتحكم في رؤية الصفوف؛ هذه المنح تفتح باب الجدول فقط.
-- ═══════════════════════════════════════════════════════════════════════

grant select on public.profiles, public.brands, public.models, public.cars,
  public.app_settings to anon, authenticated;

grant select, insert, update, delete on public.profiles, public.cars,
  public.favorites, public.saved_searches, public.conversations,
  public.messages, public.reports, public.blocks, public.push_tokens
  to authenticated;

grant select, insert, update, delete on public.brands, public.models,
  public.app_settings to authenticated; -- RLS تقيّد الكتابة بالمدراء فقط

-- تحديث إعدادات الدولة/العملة وسعر الصرف الرسمي (SY / SYP / 134)
insert into public.app_settings (key, value) values
  ('usd_to_local_rate', '134'::jsonb),
  ('country_code', '"SY"'::jsonb),
  ('local_currency', '"SYP"'::jsonb)
on conflict (key) do update set value = excluded.value;
