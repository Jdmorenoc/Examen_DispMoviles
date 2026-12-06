# Examen Final – Dispositivos Móviles

Aplicación web (pensada primero para móvil) con **login / registro** y un **CRUD de productos**.
Hecha con **React + Vite** y lista para conectarse a **Supabase**.

**Integrantes**
- Juan Diego Moreno Contreras – 0192230
- Andrés Felipe Rojas Cañizares – 0192231

## Cómo ejecutarla

```bash
npm install
npm run dev
```

Abrir http://localhost:5173

> Sin configurar nada, la app funciona en **modo local**: los usuarios y productos se guardan
> en el navegador (localStorage). Sirve para probar el diseño mientras se configura la base de datos.

## Conectar Supabase (base de datos propia)

1. Crear un proyecto en https://supabase.com
2. Ir a **SQL Editor**, pegar el contenido de [`supabase/schema.sql`](supabase/schema.sql) y ejecutarlo.
   Esto crea la tabla `productos` con seguridad por filas (cada usuario solo ve lo suyo).
3. En **Project Settings → API** copiar la *Project URL* y la *anon public key*.
4. Copiar `.env.example` como `.env` y llenar:
   ```
   VITE_SUPABASE_URL=https://xxxx.supabase.co
   VITE_SUPABASE_ANON_KEY=eyJ...
   ```
5. Reiniciar `npm run dev`. La etiqueta "Modo local" desaparece y todo pasa a guardarse en Supabase.

> Por defecto Supabase pide confirmar el correo al registrarse. Para el examen se puede desactivar en
> **Authentication → Providers → Email → Confirm email**.

## Estructura

```
src/
├── App.jsx                  # Decide si mostrar el login o el panel
├── styles.css               # Todos los estilos
├── components/
│   ├── Login.jsx            # Login y registro
│   ├── Dashboard.jsx        # Panel con estadísticas, búsqueda y lista (Read)
│   ├── ProductForm.jsx      # Modal para crear / editar (Create / Update)
│   ├── ConfirmDialog.jsx    # Confirmación para eliminar (Delete)
│   └── Icon.jsx             # Iconos SVG
└── services/
    ├── supabaseClient.js    # Crea el cliente si hay variables en .env
    ├── authService.js       # registrar, iniciarSesion, cerrarSesion, obtenerUsuarioActual
    └── productService.js    # listar, crear, actualizar, eliminar productos
supabase/
└── schema.sql               # Tabla y políticas para Supabase
```

Toda la conexión a datos está en `src/services/`. Los componentes no saben si se usa Supabase o el
modo local, así que para cambiar de base de datos solo hay que tocar esos archivos.
