# Agenda nvim-orgmode en Windows

El repositorio Mac tiene dos configuraciones para `nvim-orgmode/orgmode`:
`nvim/lua/plugins/orgmode.lua` y `nvim/lua/plugins/user_orgmode.lua`.
La primera usa `~/Documents/HK/**/*` y `Seguimiento_Actividades.org`; la segunda usa `~/Documents/Obsidian/**/*.org` y otro `Seguimiento_Actividades.org`. Se conservaron sus prioridades, estados y colores en una configuracion unificada para Windows.

La ruta de los archivos `.org` es personal, y **no se incluye en GitHub**.
Para preparar la instalacion en Windows, indicar la carpeta real de archivos `.org`:

```powershell
.\windows\install-orgmode.ps1 -OrgRoot 'RUTA_DE_TUS_ARCHIVOS_ORG'
```

De forma predeterminada solo muestra el plan. Una vez revisado, usar `-Apply`. El script exige una carpeta existente, realiza respaldo de los dos archivos de plugin, y genera `lua/config/orgmode_windows.lua` **localmente**; no copia notas ni las sube a GitHub.

Ejemplo de validacion despues de instalar: abrir Neovim y ejecutar `:Org agenda`; verificar tareas programadas de la semana y acceso a `Seguimiento_Actividades.org`.

La instalacion de Neovim y plugins de base corresponde al flujo principal. Este script solo configura el plugin; si Lazy no tiene descargado nvim-orgmode, Neovim necesitara instalarlo mediante el gestor de plugins autorizado. No modificar ni mezclar la configuracion macOS.

## Configuración validada el 2 de diciembre de 2026

La instalación anterior mediante install-orgmode.ps1 corresponde al flujo legado; no aplicarla encima de la configuración desacoplada actual. Usar los overrides user_orgmode.lua y user_obsidian.lua en lua/plugins y user_autocmds.lua en lua/config. Crear localmente config.user_paths con obsidian_root y org_default_notes_file (no publicar rutas ni notas). El init.lua termina con pcall(require, "config.user_autocmds"); keymaps.lua termina con pcall(require, "config.user_keymaps"). En obsidian.lua base, Windows requiere sustituir os.getenv("HOME") .. "/.config/obsidian" por vim.fn.expand("~/.config/obsidian") para evitar concatenar nil. Los dos workspaces fueron confirmados antes de esa corrección; repetir prueba tras cambios.

Neovim 0.12.7, Orgmode 65eed30, gramática 2.1.0 (commit 500fef8b0793cb533484dd51e61abce4856b30fb), GCC 16.2.0 x64. Tree-sitter CLI 0.27.1 en Mason. El instalador automático falló; causa raíz no establecida. Compilación manual autorizada exitosa:

```powershell
git clone --depth 1 --branch 2.1.0 https://github.com/nvim-orgmode/tree-sitter-org.git "$HOME\apps\tree-sitter-org-2.1.0"
Set-Location "$HOME\apps\tree-sitter-org-2.1.0"
gcc -o parser.so -I./src src/parser.c src/scanner.c -Os -std=c11 -shared
$LASTEXITCODE
nvim --clean --headless "+lua vim.treesitter.language.add('org', {path = vim.fn.expand('~/apps/tree-sitter-org-2.1.0/parser.so')}); local p = vim.treesitter.get_string_parser('* TODO Prueba', 'org'); print(p:parse()[1]:root():type())" +qa
```

Solo si el código de salida es 0 y la prueba devuelve document, con Neovim cerrado y tras verificar que la versión requerida sigue siendo 2.1.0, respaldar cualquier parser/lock existente antes de copiar:

```powershell
New-Item -ItemType Directory -Path "$env:LOCALAPPDATA\nvim-data\lazy\orgmode\parser" -Force
Copy-Item -LiteralPath "$HOME\apps\tree-sitter-org-2.1.0\parser.so" -Destination "$env:LOCALAPPDATA\nvim-data\lazy\orgmode\parser\org.so" -ErrorAction Stop
[IO.File]::WriteAllText("$env:LOCALAPPDATA\nvim-data\lazy\orgmode\.org-ts-lock.json",'{"version":"2.1.0"}')
Get-FileHash "$HOME\apps\tree-sitter-org-2.1.0\parser.so","$env:LOCALAPPDATA\nvim-data\lazy\orgmode\parser\org.so"
```

Los hashes coincidieron en la prueba local. No distribuir binarios compilados. Para nuevas versiones revisar el instalador y la versión requerida; no reutilizar el lock sin validar la gramática. No cambiar controles de seguridad.

checkhealth orgmode: cuatro OK, cero errores, una advertencia shellslash (sin cambio permanente). Agenda semanal y creación de proyectos/tareas, cambio de estado y prioridad comprobados. Apertura nvim . desde HOME abre agenda semanal; desde repositorio de programación conserva Oil. Desde carpeta de notas aún pendiente de prueba. Lista de pendientes real vacía, lectura del archivo confirmada; detección de tareas en agenda con datos de prueba aún pendiente. Correcciones de fecha y porcentaje aún no confirmadas funcionalmente. Keymaps locales adaptados desde Mac, no sustituir archivos Mac. Respaldo local de configuración y lazy-lock.json confirmado; plugins todavía no actualizados.
