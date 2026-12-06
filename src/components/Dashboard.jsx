import { useEffect, useMemo, useState } from 'react'
import Icon from './Icon'
import ProductForm from './ProductForm'
import ConfirmDialog from './ConfirmDialog'
import {
  listarProductos,
  crearProducto,
  actualizarProducto,
  eliminarProducto,
} from '../services/productService'

const dinero = new Intl.NumberFormat('es-CO', { style: 'currency', currency: 'COP', maximumFractionDigits: 0 })

export default function Dashboard({ usuario, onSalir }) {
  const [productos, setProductos] = useState([])
  const [cargando, setCargando] = useState(true)
  const [busqueda, setBusqueda] = useState('')
  const [formulario, setFormulario] = useState(null) // null | { producto?: {...} }
  const [aEliminar, setAEliminar] = useState(null)
  const [toast, setToast] = useState(null)

  const avisar = (texto, tipo = 'ok') => {
    setToast({ texto, tipo })
    setTimeout(() => setToast(null), 2600)
  }

  useEffect(() => {
    listarProductos(usuario.id)
      .then(setProductos)
      .catch((e) => avisar(e.message, 'error'))
      .finally(() => setCargando(false))
  }, [usuario.id])

  const filtrados = useMemo(() => {
    const q = busqueda.trim().toLowerCase()
    if (!q) return productos
    return productos.filter((p) => p.nombre.toLowerCase().includes(q) || p.categoria.toLowerCase().includes(q))
  }, [productos, busqueda])

  const stats = useMemo(
    () => ({
      total: productos.length,
      unidades: productos.reduce((s, p) => s + Number(p.stock), 0),
      valor: productos.reduce((s, p) => s + Number(p.precio) * Number(p.stock), 0),
    }),
    [productos]
  )

  const guardar = async (datos) => {
    const existente = formulario?.producto
    if (existente) {
      const act = await actualizarProducto(usuario.id, existente.id, datos)
      setProductos((lista) => lista.map((p) => (p.id === act.id ? act : p)))
      avisar('Producto actualizado')
    } else {
      const nuevo = await crearProducto(usuario.id, datos)
      setProductos((lista) => [nuevo, ...lista])
      avisar('Producto creado')
    }
    setFormulario(null)
  }

  const confirmarEliminar = async () => {
    try {
      await eliminarProducto(usuario.id, aEliminar.id)
      setProductos((lista) => lista.filter((p) => p.id !== aEliminar.id))
      avisar('Producto eliminado')
    } catch (e) {
      avisar(e.message, 'error')
    }
    setAEliminar(null)
  }

  const nombreMostrar = usuario.nombre || usuario.email.split('@')[0]

  return (
    <div className="app">
      <header className="barra">
        <div className="marca">
          <span className="logo-mini"><Icon name="box" size={20} /></span>
          <span>Mis Productos</span>
        </div>
        <div className="usuario">
          <span className="avatar">{nombreMostrar[0].toUpperCase()}</span>
          <span className="usuario-nombre">{nombreMostrar}</span>
          <button className="btn-icono" onClick={onSalir} title="Cerrar sesión" aria-label="Cerrar sesión">
            <Icon name="logout" />
          </button>
        </div>
      </header>

      <main className="contenido">
        <section className="saludo">
          <h1>Hola, {nombreMostrar} 👋</h1>
          <p className="texto-suave">Administra tu inventario de forma rápida y sencilla.</p>
        </section>

        <section className="stats">
          <div className="stat">
            <span className="stat-icono morado"><Icon name="box" /></span>
            <div><small>Productos</small><strong>{stats.total}</strong></div>
          </div>
          <div className="stat">
            <span className="stat-icono azul"><Icon name="layers" /></span>
            <div><small>Unidades</small><strong>{stats.unidades}</strong></div>
          </div>
          <div className="stat">
            <span className="stat-icono verde"><Icon name="money" /></span>
            <div><small>Valor total</small><strong>{dinero.format(stats.valor)}</strong></div>
          </div>
        </section>

        <section className="panel">
          <div className="panel-cabecera">
            <label className="buscador">
              <Icon name="search" size={18} />
              <input placeholder="Buscar por nombre o categoría…" value={busqueda} onChange={(e) => setBusqueda(e.target.value)} />
            </label>
            <button className="btn btn-primario" onClick={() => setFormulario({})}>
              <Icon name="plus" size={18} /> Nuevo
            </button>
          </div>

          {cargando ? (
            <div className="vacio"><div className="spinner grande" /></div>
          ) : filtrados.length === 0 ? (
            <div className="vacio">
              <span className="vacio-icono"><Icon name="box" size={34} /></span>
              <h3>{productos.length ? 'Sin resultados' : 'Aún no tienes productos'}</h3>
              <p className="texto-suave">
                {productos.length ? 'Prueba con otra búsqueda.' : 'Crea tu primer producto con el botón "Nuevo".'}
              </p>
            </div>
          ) : (
            <ul className="lista">
              {filtrados.map((p) => (
                <li key={p.id} className="item">
                  <div className="item-info">
                    <div className="item-titulo">
                      <strong>{p.nombre}</strong>
                      <span className="etiqueta">{p.categoria}</span>
                    </div>
                    {p.descripcion && <p className="texto-suave item-desc">{p.descripcion}</p>}
                  </div>
                  <div className="item-datos">
                    <span className="precio">{dinero.format(p.precio)}</span>
                    <span className={`stock ${Number(p.stock) === 0 ? 'agotado' : Number(p.stock) < 5 ? 'bajo' : ''}`}>
                      {Number(p.stock) === 0 ? 'Agotado' : `${p.stock} en stock`}
                    </span>
                  </div>
                  <div className="item-acciones">
                    <button className="btn-icono" onClick={() => setFormulario({ producto: p })} title="Editar" aria-label="Editar">
                      <Icon name="edit" size={18} />
                    </button>
                    <button className="btn-icono peligro" onClick={() => setAEliminar(p)} title="Eliminar" aria-label="Eliminar">
                      <Icon name="trash" size={18} />
                    </button>
                  </div>
                </li>
              ))}
            </ul>
          )}
        </section>
      </main>

      {formulario && (
        <ProductForm inicial={formulario.producto} onGuardar={guardar} onCerrar={() => setFormulario(null)} />
      )}

      {aEliminar && (
        <ConfirmDialog
          titulo="¿Eliminar producto?"
          mensaje={`"${aEliminar.nombre}" se eliminará de forma permanente.`}
          onConfirmar={confirmarEliminar}
          onCancelar={() => setAEliminar(null)}
        />
      )}

      {toast && <div className={`toast ${toast.tipo}`}>{toast.texto}</div>}
    </div>
  )
}
