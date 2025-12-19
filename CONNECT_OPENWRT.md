# Conectar Router OpenWRT a OpenWISP

Sigue estos pasos para conectar tu router OpenWRT (192.168.1.1) al controlador OpenWISP (red.hotelposadadelcobre.com).

## 1. Obtener Credenciales y URL

1.  Accede a tu dashboard: [https://red.hotelposadadelcobre.com/](https://red.hotelposadadelcobre.com/)
2.  Inicia sesión (usuario/contraseña por defecto `admin`/`admin` si no la has cambiado).
3.  Asegúrate de tener una **Organización** creada (ej. "Hotel Posada del Cobre").
4.  Si es la primera vez, el sistema puede estar usando una "Shared Secret" por defecto o necesitarás crear una configuración.

## 2. Acceder al Router OpenWRT

Necesitas acceder por SSH a tu router. Abre una terminal (PowerShell o CMD):

```powershell
ssh root@192.168.1.1
```
*(Ingresa tu contraseña de OpenWRT cuando la pida)*

## 3. Instalar Agente OpenWISP

Una vez dentro del router, ejecuta los siguientes comandos para instalar el agente:

```bash
# Actualizar lista de paquetes
opkg update

# Instalar OpenWISP Config (versión OpenSSL recomendada)
opkg install openwisp-config-openssl openwisp-monitoring
```

> **Nota:** Si tu router tiene poco espacio, puedes intentar con `openwisp-config-wolfssl` si está disponible, pero `openssl` es estándar.

## 4. Configurar la Conexión

Edita el archivo de configuración `/etc/config/openwisp`. Puedes usar `vi`:

```bash
vi /etc/config/openwisp
```

Modifica o añade el bloque `controller` con tus datos:

```config
config controller 'http'
    list url 'https://red.hotelposadadelcobre.com/'
    option verify_ssl '0'  # Cambiar a '1' si tienes certificados válidos (LetsEncrypt/Cloudflare)
    option organization_uuid 'TU_UUID_DE_ORGANIZACION'
    option shared_secret 'TU_SECRETO_COMPARTIDO'
    option consistent_key '1'
    option mac_address_interface 'br-lan'
```

> **¿Dónde obtengo el UUID y Secret?**
> En OpenWISP Dashboard > Organizations > Selecciona tu organización > Mira la URL para el UUID o busca en la configuración general si hay un secret global definido.
>
> **Método Alternativo (Más fácil):**
> En el Dashboard, ve a "Devices" > "Catalog" > "Register New Device" (o similar) y busca instrucciones para "Download Configuration" o un script de auto-registro si está habilitado.

## 5. Iniciar y Verificar

Reinicia el servicio para aplicar cambios:

```bash
/etc/init.d/openwisp_config restart
/etc/init.d/openwisp_monitoring restart
```

Verifica los logs para ver si conectó:

```bash
logread | grep openwisp
```

Si ves mensajes de "Registration successful" o "Config applied", ¡ya está conectado!
Tu router aparecerá en la pestaña **Devices** del dashboard.
