/// Supabase connection settings.
///
/// The anon key is **public by design** — it's safe to ship in the app; your
/// data is protected by Row-Level Security policies on the server. (The
/// database password is NOT here and must never be in the app.)
abstract final class SupabaseConfig {
  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://siacjolwlysyymlbserd.supabase.co',
  );

  static const anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNpYWNqb2x3bHlzeXltbGJzZXJkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODE4NjI1OTgsImV4cCI6MjA5NzQzODU5OH0.8EH9dsmYsI44wRqzHsiRZ8ecl5ym69q22edvYffpJsA',
  );
}
