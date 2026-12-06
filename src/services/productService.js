/**
 * CRUD de productos.
 * - Con Supabase: tabla "productos" (ver supabase/schema.sql).
 * - Sin Supabase: localStorage, separado por usuario.
 *
 * Forma de un producto:
 * { id, nombre, categoria, precio, stock, descripcion, created_at }
 */
import { supabase } from './supabaseClient'

const TABLA = 'productos'
const keyLocal = (userId) => `demo_productos_${userId}`

const leer = (userId) => {
  try { return JSON.parse(localStorage.getItem(keyLocal(userId))) ?? [] } catch { return [] }
}
const guardar = (userId, lista) => localStorage.setItem(keyLocal(userId), JSON.stringify(lista))

const limpiar = (p) => ({
  nombre: p.nombre.trim(),
  categoria: p.categoria.trim(),
  precio: Number(p.precio),
  stock: Number(p.stock),
  descripcion: (p.descripcion ?? '').trim(),
})

// READ
export async function listarProductos(userId) {
  if (supabase) {
    const { data, error } = await supabase
      .from(TABLA)
      .select('*')
      .order('created_at', { ascending: false })
    if (error) throw new Error(error.message)
    return data
  }
  return leer(userId)
}

// CREATE
export async function crearProducto(userId, producto) {
  if (supabase) {
    const { data, error } = await supabase
      .from(TABLA)
      .insert({ ...limpiar(producto), user_id: userId })
      .select()
      .single()
    if (error) throw new Error(error.message)
    return data
  }
  const nuevo = { id: crypto.randomUUID(), ...limpiar(producto), created_at: new Date().toISOString() }
  guardar(userId, [nuevo, ...leer(userId)])
  return nuevo
}

// UPDATE
export async function actualizarProducto(userId, id, cambios) {
  if (supabase) {
    const { data, error } = await supabase
      .from(TABLA)
      .update(limpiar(cambios))
      .eq('id', id)
      .select()
      .single()
    if (error) throw new Error(error.message)
    return data
  }
  let actualizado
  const lista = leer(userId).map((p) => (p.id === id ? (actualizado = { ...p, ...limpiar(cambios) }) : p))
  guardar(userId, lista)
  return actualizado
}

// DELETE
export async function eliminarProducto(userId, id) {
  if (supabase) {
    const { error } = await supabase.from(TABLA).delete().eq('id', id)
    if (error) throw new Error(error.message)
    return
  }
  guardar(userId, leer(userId).filter((p) => p.id !== id))
}
