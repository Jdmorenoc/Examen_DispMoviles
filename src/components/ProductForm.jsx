import { useState } from 'react'
import Icon from './Icon'

const VACIO = { nombre: '', categoria: '', precio: '', stock: '', descripcion: '' }

export default function ProductForm({ inicial, onGuardar, onCerrar }) {
  const editando = Boolean(inicial)
  const [form, setForm] = useState(inicial ? { ...VACIO, ...inicial } : VACIO)
  const [error, setError] = useState('')
  const [guardando, setGuardando] = useState(false)

  const cambiar = (e) => setForm({ ...form, [e.target.name]: e.target.value })

  const enviar = async (e) => {
    e.preventDefault()
    if (!form.nombre.trim()) return setError('El nombre es obligatorio')
    if (!form.categoria.trim()) return setError('La categoría es obligatoria')
    if (form.precio === '' || Number(form.precio) < 0) return setError('Escribe un precio válido')
    if (form.stock === '' || Number(form.stock) < 0 || !Number.isInteger(Number(form.stock)))
      return setError('El stock debe ser un número entero')

    setGuardando(true)
    try {
      await onGuardar(form)
    } catch (err) {
      setError(err.message)
      setGuardando(false)
    }
  }

  return (
    <div className="modal-fondo" onMouseDown={(e) => e.target === e.currentTarget && onCerrar()}>
      <form className="modal" onSubmit={enviar} noValidate>
        <div className="modal-cabecera">
          <h2>{editando ? 'Editar producto' : 'Nuevo producto'}</h2>
          <button type="button" className="btn-icono" onClick={onCerrar} aria-label="Cerrar">
            <Icon name="close" />
          </button>
        </div>

        <div className="grid-form">
          <label className="campo-form completo">
            <span>Nombre</span>
            <input name="nombre" value={form.nombre} onChange={cambiar} placeholder="Ej. Audífonos Bluetooth" autoFocus />
          </label>
          <label className="campo-form completo">
            <span>Categoría</span>
            <input name="categoria" value={form.categoria} onChange={cambiar} placeholder="Ej. Tecnología" />
          </label>
          <label className="campo-form">
            <span>Precio</span>
            <input name="precio" type="number" min="0" step="0.01" value={form.precio} onChange={cambiar} placeholder="0" />
          </label>
          <label className="campo-form">
            <span>Stock</span>
            <input name="stock" type="number" min="0" step="1" value={form.stock} onChange={cambiar} placeholder="0" />
          </label>
          <label className="campo-form completo">
            <span>Descripción</span>
            <textarea name="descripcion" rows="3" value={form.descripcion} onChange={cambiar} placeholder="Opcional" />
          </label>
        </div>

        {error && <div className="mensaje error">{error}</div>}

        <div className="modal-acciones">
          <button type="button" className="btn btn-suave" onClick={onCerrar}>Cancelar</button>
          <button className="btn btn-primario" disabled={guardando}>
            {guardando ? <span className="spinner" /> : editando ? 'Guardar cambios' : 'Crear producto'}
          </button>
        </div>
      </form>
    </div>
  )
}
