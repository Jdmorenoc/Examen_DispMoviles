import { useEffect, useState } from 'react'
import Login from './components/Login'
import Dashboard from './components/Dashboard'
import { obtenerUsuarioActual, cerrarSesion } from './services/authService'

export default function App() {
  const [usuario, setUsuario] = useState(null)
  const [cargando, setCargando] = useState(true)

  useEffect(() => {
    obtenerUsuarioActual()
      .then(setUsuario)
      .finally(() => setCargando(false))
  }, [])

  const salir = async () => {
    await cerrarSesion()
    setUsuario(null)
  }

  if (cargando) {
    return (
      <div className="pantalla-centro">
        <div className="spinner grande" />
      </div>
    )
  }

  return usuario ? <Dashboard usuario={usuario} onSalir={salir} /> : <Login onEntrar={setUsuario} />
}
