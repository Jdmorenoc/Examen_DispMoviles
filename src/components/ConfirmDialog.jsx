import { useState } from 'react'
import Icon from './Icon'

export default function ConfirmDialog({ titulo, mensaje, onConfirmar, onCancelar }) {
  const [trabajando, setTrabajando] = useState(false)

  const confirmar = async () => {
    setTrabajando(true)
    try {
      await onConfirmar()
    } finally {
      setTrabajando(false)
    }
  }

  return (
    <div className="modal-fondo" onMouseDown={(e) => e.target === e.currentTarget && onCancelar()}>
      <div className="modal modal-pequeno">
        <div className="icono-peligro"><Icon name="alert" size={26} /></div>
        <h2>{titulo}</h2>
        <p className="texto-suave">{mensaje}</p>
        <div className="modal-acciones">
          <button className="btn btn-suave" onClick={onCancelar}>Cancelar</button>
          <button className="btn btn-peligro" onClick={confirmar} disabled={trabajando}>
            {trabajando ? <span className="spinner" /> : 'Eliminar'}
          </button>
        </div>
      </div>
    </div>
  )
}
