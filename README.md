# Agents · reloj de agentes

App de Apple Watch (SwiftUI, solo reloj) que muestra las sesiones de Claude de la flota de Jerry y deja parar, pausar
y reanudar cada una. Los datos salen de la Torre (`GET /api/v1/reloj`, ver `docs/RELOJ.md` en `torre-control`).

- **agents:** cuadrícula de 2×2 con el bichito, el nombre, el estado y lo que hace (o hace cuánto terminó).
- **Detalle:** `doing now`, `context` con su barra, `tokens / cost / turns`, `last prompt`, parar el turno y pausar.

Sin `TORRE_HOST` ni `RELOJ_TOKEN` arranca en modo demo con los cuatro agentes de la foto de referencia.

## Compilar sin Mac propio

| Cómo | Comando |
|---|---|
| Probar en el simulador (Mac de Instabox) | `scripts/simulador.sh` deja `capturas/agents.png` y `capturas/detalle.png` |
| Subir a TestFlight desde un Mac | `scripts/testflight.sh` con las variables que lista el script |
| Subir a TestFlight desde GitHub | Actions → TestFlight → Run workflow (o en cada push a main con la variable `TESTFLIGHT_LISTO=1`) (secretos: `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8`, `RELOJ_TEAM`, `RELOJ_BUNDLE_ID`, `TORRE_HOST`, `RELOJ_TOKEN`) |

El proyecto de Xcode no está en el repo: lo genera `xcodegen generate` desde `project.yml`.

## Una sola vez, en la web de Apple

1. Apple Developer Program activo (US$99 al año).
2. En App Store Connect, crear la app con un bundle id propio (p. ej. `com.tunombre.agentes`), plataforma watchOS.
3. Users and Access → Integrations → App Store Connect API: una llave con rol App Manager. Bajar el `.p8`
   (se baja una sola vez) y anotar el Key ID y el Issuer ID.
4. En el iPhone, la app TestFlight: cada versión que se sube aparece ahí y se instala en el reloj.
