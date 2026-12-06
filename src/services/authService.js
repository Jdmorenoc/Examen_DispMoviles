/**
 * Servicio de autenticación.
 * - Con Supabase: usa supabase.auth (correo + contraseña).
 * - Sin Supabase: guarda los usuarios en localStorage (solo para desarrollo / demo).
 *
 * Todas las funciones devuelven / lanzan lo mismo en ambos modos, así que
 * los componentes no necesitan saber cuál se está usando.
 */
import { supabase } from './supabaseClient'

const USERS_KEY = 'demo_users'
const SESSION_KEY = 'demo_session'

const leer = (k, def) => {
  try { return JSON.parse(localStorage.getItem(k)) ?? def } catch { return def }
}
const guardar = (k, v) => localStorage.setItem(k, JSON.stringify(v))

async function hash(texto) {
  const data = new TextEncoder().encode(texto)
  const buf = await crypto.subtle.digest('SHA-256', data)
  return [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, '0')).join('')
}

/** Devuelve el usuario con sesión activa o null. Forma: { id, email, nombre } */
export async function obtenerUsuarioActual() {
  if (supabase) {
    const { data } = await supabase.auth.getSession()
    const u = data.session?.user
    return u ? { id: u.id, email: u.email, nombre: u.user_metadata?.nombre ?? '' } : null
  }
  return leer(SESSION_KEY, null)
}

export async function registrar({ nombre, email, password }) {
  if (supabase) {
    const { data, error } = await supabase.auth.signUp({
      email,
      password,
      options: { data: { nombre } },
    })
    if (error) throw new Error(traducirError(error.message))
    // Si el proyecto exige confirmar el correo, no habrá sesión todavía.
    if (!data.session) return { requiereConfirmacion: true }
    const u = data.user
    return { usuario: { id: u.id, email: u.email, nombre } }
  }

  const usuarios = leer(USERS_KEY, [])
  if (usuarios.some((u) => u.email === email)) throw new Error('Ya existe una cuenta con ese correo')
  const nuevo = { id: crypto.randomUUID(), nombre, email, password: await hash(password) }
  guardar(USERS_KEY, [...usuarios, nuevo])
  const usuario = { id: nuevo.id, email, nombre }
  guardar(SESSION_KEY, usuario)
  return { usuario }
}

export async function iniciarSesion({ email, password }) {
  if (supabase) {
    const { data, error } = await supabase.auth.signInWithPassword({ email, password })
    if (error) throw new Error(traducirError(error.message))
    const u = data.user
    return { id: u.id, email: u.email, nombre: u.user_metadata?.nombre ?? '' }
  }

  const usuarios = leer(USERS_KEY, [])
  const pass = await hash(password)
  const encontrado = usuarios.find((u) => u.email === email && u.password === pass)
  if (!encontrado) throw new Error('Correo o contraseña incorrectos')
  const usuario = { id: encontrado.id, email, nombre: encontrado.nombre }
  guardar(SESSION_KEY, usuario)
  return usuario
}

export async function cerrarSesion() {
  if (supabase) {
    await supabase.auth.signOut()
    return
  }
  localStorage.removeItem(SESSION_KEY)
}

function traducirError(msg) {
  const m = msg.toLowerCase()
  if (m.includes('invalid login')) return 'Correo o contraseña incorrectos'
  if (m.includes('already registered')) return 'Ya existe una cuenta con ese correo'
  if (m.includes('email not confirmed')) return 'Debes confirmar tu correo antes de entrar'
  if (m.includes('password should be')) return 'La contraseña debe tener al menos 6 caracteres'
  if (m.includes('is invalid')) return 'Ese correo no es válido, usa un correo real'
  if (m.includes('rate limit')) return 'Demasiados intentos, espera un momento e inténtalo de nuevo'
  if (m.includes('not authorized')) return 'No se pudo enviar el correo de confirmación a esa dirección'
  return msg
}
