import { useState } from 'react'
import Icon from './Icon'
import { iniciarSesion, registrar } from '../services/authService'
import { usandoSupabase } from '../services/supabaseClient'

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/

export default function Login({ onEntrar }) {
  const [modo, setModo] = useState('login') // 'login' | 'registro'
  const [form, setForm] = useState({ nombre: '', email: '', password: '', confirmar: '' })
  const [verPass, setVerPass] = useState(false)
  const [error, setError] = useState('')
  const [aviso, setAviso] = useState('')
  const [enviando, setEnviando] = useState(false)

  const esRegistro = modo === 'registro'
  const cambiar = (e) => setForm({ ...form, [e.target.name]: e.target.value })

  const cambiarModo = () => {
    setModo(esRegistro ? 'login' : 'registro')
    setError('')
    setAviso('')
  }

  const validar = () => {
    if (esRegistro && form.nombre.trim().length < 2) return 'Escribe tu nombre'
    if (!EMAIL_RE.test(form.email)) return 'Escribe un correo válido'
    if (form.password.length < 6) return 'La contraseña debe tener al menos 6 caracteres'
    if (esRegistro && form.password !== form.confirmar) return 'Las contraseñas no coinciden'
    return ''
  }

  const enviar = async (e) => {
    e.preventDefault()
    setError('')
    setAviso('')
    const msg = validar()
    if (msg) return setError(msg)

    setEnviando(true)
    try {
      const email = form.email.trim().toLowerCase()
      if (esRegistro) {
        const res = await registrar({ nombre: form.nombre.trim(), email, password: form.password })
        if (res.requiereConfirmacion) {
          setAviso('Cuenta creada. Revisa tu correo para confirmarla y luego inicia sesión.')
          setModo('login')
        } else {
          onEntrar(res.usuario)
        }
      } else {
        onEntrar(await iniciarSesion({ email, password: form.password }))
      }
    } catch (err) {
      setError(err.message)
    } finally {
      setEnviando(false)
    }
  }

  return (
    <div className="login-fondo">
      <div className="burbuja b1" />
      <div className="burbuja b2" />

      <div className="login-card">
        <div className="logo">
          <Icon name="box" size={30} />
        </div>
        <h1>{esRegistro ? 'Crear cuenta' : '¡Bienvenido!'}</h1>
        <p className="subtitulo">
          {esRegistro ? 'Regístrate para gestionar tus productos' : 'Inicia sesión para continuar'}
        </p>

        <form onSubmit={enviar} noValidate>
          {esRegistro && (
            <label className="campo">
              <Icon name="user" />
              <input name="nombre" placeholder="Nombre completo" value={form.nombre} onChange={cambiar} autoComplete="name" />
            </label>
          )}

          <label className="campo">
            <Icon name="mail" />
            <input name="email" type="email" placeholder="Correo electrónico" value={form.email} onChange={cambiar} autoComplete="email" />
          </label>

          <label className="campo">
            <Icon name="lock" />
            <input
              name="password"
              type={verPass ? 'text' : 'password'}
              placeholder="Contraseña"
              value={form.password}
              onChange={cambiar}
              autoComplete={esRegistro ? 'new-password' : 'current-password'}
            />
            <button type="button" className="ojo" onClick={() => setVerPass(!verPass)} aria-label="Mostrar contraseña">
              <Icon name={verPass ? 'eyeOff' : 'eye'} size={18} />
            </button>
          </label>

          {esRegistro && (
            <label className="campo">
              <Icon name="lock" />
              <input
                name="confirmar"
                type={verPass ? 'text' : 'password'}
                placeholder="Confirmar contraseña"
                value={form.confirmar}
                onChange={cambiar}
                autoComplete="new-password"
              />
            </label>
          )}

          {error && <div className="mensaje error">{error}</div>}
          {aviso && <div className="mensaje ok">{aviso}</div>}

          <button className="btn btn-primario btn-bloque" disabled={enviando}>
            {enviando ? <span className="spinner" /> : esRegistro ? 'Registrarme' : 'Iniciar sesión'}
          </button>
        </form>

        <p className="cambiar-modo">
          {esRegistro ? '¿Ya tienes cuenta?' : '¿No tienes cuenta?'}{' '}
          <button type="button" onClick={cambiarModo}>
            {esRegistro ? 'Inicia sesión' : 'Regístrate'}
          </button>
        </p>

        {!usandoSupabase && <span className="chip-modo">Modo local · sin base de datos</span>}
      </div>
    </div>
  )
}
