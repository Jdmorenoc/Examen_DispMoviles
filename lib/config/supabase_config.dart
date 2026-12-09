/// Datos del proyecto de Supabase (Project Settings > API).
///
/// La "publishable key" es pública por diseño: la seguridad la dan las políticas
/// RLS de la tabla (cada usuario solo ve sus propios productos).
/// Nunca pongas aquí la "service_role key".
class SupabaseConfig {
  static const url = 'https://kmatfjjnrrgbqbwzdhof.supabase.co';
  static const publishableKey = 'sb_publishable_cCIZxRs2FCBulSWjmdewDA_eIp8rrzm';
}
