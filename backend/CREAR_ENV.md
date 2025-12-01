# Crear Archivo .env

Para continuar con la migración de Prisma, necesitas crear un archivo `.env` en el directorio `backend/` con la cadena de conexión a tu base de datos PostgreSQL.

## Instrucciones

1. **Copia el archivo de ejemplo:**
   ```powershell
   cd backend
   Copy-Item .env.example .env
   ```

2. **Edita el archivo `.env`** y reemplaza los valores con tus credenciales reales:
   ```
   DATABASE_URL="postgresql://USUARIO:PASSWORD@HOST:PUERTO/DATABASE"
   ```

   **Ejemplo:**
   ```
   DATABASE_URL="postgresql://postgres:mipassword@localhost:5432/mydatabase"
   ```

3. **Valores a reemplazar:**
   - `USUARIO`: Tu usuario de PostgreSQL (ej: postgres)
   - `PASSWORD`: Tu contraseña de PostgreSQL
   - `HOST`: Host donde está la BD (ej: localhost, 127.0.0.1, o una IP)
   - `PUERTO`: Puerto de PostgreSQL (por defecto 5432)
   - `DATABASE`: Nombre de tu base de datos

## Verificar Conexión

Una vez creado el `.env`, puedes verificar la conexión con:

```powershell
npx prisma db pull
```

O continuar con la migración:

```powershell
npx prisma migrate dev --name nueva_estructura_ddd
```

