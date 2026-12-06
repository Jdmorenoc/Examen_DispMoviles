import { createClient } from '@supabase/supabase-js'

const url = import.meta.env.VITE_SUPABASE_URL
const anonKey = import.meta.env.VITE_SUPABASE_ANON_KEY

// Si hay credenciales en el .env se usa Supabase; si no, la app funciona en modo local.
export const supabase = url && anonKey ? createClient(url, anonKey) : null
export const usandoSupabase = Boolean(supabase)
