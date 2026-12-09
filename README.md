# Examen Final – Dispositivos Móviles

Aplicación móvil en **Flutter** con **login / registro** y un **CRUD de productos**,
usando **Supabase** como base de datos y autenticación.

**Integrantes**
- Juan Diego Moreno Contreras – 0192230
- Andrés Felipe Rojas Cañizares – 0192231

## Funcionalidades

- Inicio de sesión y registro con correo y contraseña (Supabase Auth), con validaciones y mensajes en español.
- La sesión se mantiene al cerrar y abrir la app.
- Pantalla de inicio con resumen: total de productos, unidades y valor del inventario.
- Buscador por nombre o categoría y recarga deslizando hacia abajo.
- **Crear** y **editar** productos en una hoja inferior con formulario validado.
- **Eliminar** con diálogo de confirmación.
- Cada usuario solo ve y modifica sus propios productos (políticas RLS en Supabase).

## Cómo ejecutarla

Requisitos: Flutter 3.x (`flutter doctor` sin errores).

```bash
flutter pub get
flutter run            # en un emulador o celular conectado
flutter run -d chrome  # para probarla en el navegador
```

## Base de datos (Supabase)

El proyecto ya está conectado a un proyecto de Supabase. Los datos de conexión están en
[`lib/config/supabase_config.dart`](lib/config/supabase_config.dart). La *publishable key* es pública
por diseño; la seguridad la dan las políticas de la tabla.

Para usar otro proyecto de Supabase:

1. Crear el proyecto en https://supabase.com
2. En **SQL Editor**, ejecutar [`supabase/schema.sql`](supabase/schema.sql) (crea la tabla `productos` y sus políticas).
3. Copiar la *Project URL* y la *publishable key* (Project Settings → API) en `lib/config/supabase_config.dart`.

> Para que cualquiera pueda registrarse sin confirmar el correo, desactivar
> **Authentication → Sign In / Providers → Email → Confirm email**.

## Estructura

```
lib/
├── main.dart                    # Inicia Supabase y decide entre login e inicio
├── config/supabase_config.dart  # URL y clave del proyecto
├── theme/app_theme.dart         # Colores, fuente (Poppins) y estilos
├── models/producto.dart         # Modelo Producto
├── services/
│   ├── auth_service.dart        # Registro, login, logout
│   └── producto_service.dart    # listar, crear, actualizar, eliminar
├── screens/
│   ├── login_screen.dart        # Login y registro
│   └── home_screen.dart         # Inicio con resumen, búsqueda y lista (CRUD)
└── widgets/                     # Tarjeta de producto, formulario, botones, etc.
supabase/
└── schema.sql                   # Tabla y políticas
```
