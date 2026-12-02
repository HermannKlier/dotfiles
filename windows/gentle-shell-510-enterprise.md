# Gentle Shell 5.1.0 — Windows Enterprise
Estado observado 2026-12-01. Instalación local validada; recuperación automatizada pendiente de pruebas.
## Arquitectura
- Node.js 24.17.0 y npm 11.13.0 de usuario; gentle-pi@5.1.0 global, Pi integrado 1.7.0.
- Lanzador apps\bin\gentle-shell.cmd, home .gentle-shell\agent.
- Engram 3.6.0 en apps\engram\engram.exe, puerto 7437; gentle-engram 0.4.2 físicamente instalado, declaración npm:gentle-engram sin pin. No ejecutar actualización masiva de extensiones.
- Claude Bridge 0.12.0 instalado; NaN y GPT-6.2 no probados funcionalmente. Gentle AI nativo 5.1.0 ausente; setup --check informa never-provisioned. No intentar eludir políticas TI.
- Herdr 0.9.5, WezTerm 20240203-110809-5046fc22; WezTerm abre Herdr por ruta directa.
## Evidencia
Arranque desde lanzador y terminal nueva, interfaz con memoria ready; doctor 10/10, lectura, escritura y recuperación de una observación de prueba; delegación explore completada. 10 agentes, 17 skills y 59 herramientas observados. No se verificó el modelo del subagente ni reinicio completo del equipo.
## Recuperación
Instalar Node/npm y dependencias autorizadas por TI. Revisar scripts y ejecutar bootstrap en preview. El nuevo setup-gentle-shell-510.ps1 propone instalación JS de versión fija, sin instalar el componente nativo. -Apply NO probado en PC nueva. No usar instaladores 480/490. Restaurar Engram autorizado y verificar /compatibility (ready y active_reuse_authorized true) antes de usar el lanzador que especifica ENGRAM_URL y ENGRAM_BIN; dichos valores omiten la detección automática, no son autorización para usar un servidor incompatible. No ejecutar memory migrate ni sustituir Engram sin respaldo y revisión. Instalar extensión 0.4.2 por separado; autenticar localmente. Validar memoria y delegación de nuevo. 
## Limpieza observada
Eliminadas instalaciones 4.8/4.9, bundle antiguo, Pi 0.73.1 y Node 20.17.0; PATH depurado. 14 archivos de sesiones respaldados y hashes comprobados, registro ATL y PATH respaldados localmente. No se conservan ejecutables anteriores como estrategia de recuperación. No se ha comprobado contenido de respaldos anteriores.
## Privacidad
Repositorio público: nunca subir auth.json, memorias, sesiones, tokens, archivos de trabajo ni configuraciones privadas. Usar respaldos corporativos autorizados.
