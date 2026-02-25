# node_agent_ui

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Supabase: scan des tables `public`

Pour que l'application liste dynamiquement les tables du schéma `public`, créer la fonction SQL suivante dans Supabase (SQL Editor):

```sql
create or replace function public.list_public_tables()
returns table (table_name text)
language sql
security definer
set search_path = public
as $$
	select t.table_name::text
	from information_schema.tables t
	where t.table_schema = 'public'
		and t.table_type = 'BASE TABLE'
	order by t.table_name;
$$;

grant execute on function public.list_public_tables() to anon, authenticated;
```
