-- Datos de prueba realistas para Wiki.js (Onnera)
-- Ejecutar después de completar el setup inicial de Wiki.js

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pages WHERE path = 'home' LIMIT 1) THEN
    RAISE EXCEPTION 'Demo data already seeded (page home exists). Drop pages first to re-run.';
  END IF;
END $$;

BEGIN;

-- Usuarios adicionales (misma contraseña demo que admin: OnneraDemo2026!)
INSERT INTO users (email, name, "providerKey", password, "tfaIsActive", "jobTitle", location, timezone, "isSystem", "isActive", "isVerified", "mustChangePwd", "createdAt", "updatedAt", "localeCode", "defaultEditor")
VALUES
  ('laura.chen@onnera.local', 'Laura Chen', 'local', '$2a$12$WqSsu/TJiDKa2ojkmN6FHu5VtEZ10rwmzIFTn2FtZGQICpR2zFol.', false, 'Engineering Lead', 'Barcelona', 'Europe/Madrid', false, true, true, false, '2026-01-10T09:00:00.000Z', '2026-05-10T14:30:00.000Z', 'en', 'markdown'),
  ('marco.rios@onnera.local', 'Marco Ríos', 'local', '$2a$12$WqSsu/TJiDKa2ojkmN6FHu5VtEZ10rwmzIFTn2FtZGQICpR2zFol.', false, 'Product Manager', 'Madrid', 'Europe/Madrid', false, true, true, false, '2026-01-15T09:00:00.000Z', '2026-05-12T11:00:00.000Z', 'en', 'markdown'),
  ('elena.vazquez@onnera.local', 'Elena Vázquez', 'local', '$2a$12$WqSsu/TJiDKa2ojkmN6FHu5VtEZ10rwmzIFTn2FtZGQICpR2zFol.', false, 'People Operations', 'Valencia', 'Europe/Madrid', false, true, true, false, '2026-02-01T09:00:00.000Z', '2026-05-08T16:45:00.000Z', 'en', 'markdown'),
  ('pablo.nunez@onnera.local', 'Pablo Núñez', 'local', '$2a$12$WqSsu/TJiDKa2ojkmN6FHu5VtEZ10rwmzIFTn2FtZGQICpR2zFol.', false, 'Account Executive', 'Sevilla', 'Europe/Madrid', false, true, true, false, '2026-02-20T09:00:00.000Z', '2026-05-14T10:15:00.000Z', 'en', 'markdown');

-- Grupos departamentales
INSERT INTO groups (name, permissions, "pageRules", "isSystem", "createdAt", "updatedAt", "redirectOnLogin")
VALUES
  ('Engineering', '["read:pages","read:assets","read:comments","write:comments","write:pages","manage:pages"]', '[{"id":"eng","roles":["read:pages","read:assets","write:pages"],"match":"START","deny":false,"path":"engineering","locales":[]},{"id":"eng2","roles":["read:pages","read:assets"],"match":"START","deny":false,"path":"ingenieria","locales":[]}]', false, '2026-01-10T09:00:00.000Z', '2026-01-10T09:00:00.000Z', '/'),
  ('Product', '["read:pages","read:assets","read:comments","write:comments","write:pages"]', '[{"id":"prod","roles":["read:pages","write:pages"],"match":"START","deny":false,"path":"product","locales":[]},{"id":"prod2","roles":["read:pages","write:pages"],"match":"START","deny":false,"path":"producto","locales":[]}]', false, '2026-01-10T09:00:00.000Z', '2026-01-10T09:00:00.000Z', '/'),
  ('People', '["read:pages","read:assets","read:comments","write:pages"]', '[{"id":"hr","roles":["read:pages","write:pages"],"match":"START","deny":false,"path":"hr","locales":[]},{"id":"hr2","roles":["read:pages","write:pages"],"match":"START","deny":false,"path":"rrhh","locales":[]}]', false, '2026-01-10T09:00:00.000Z', '2026-01-10T09:00:00.000Z', '/');

INSERT INTO "userGroups" ("userId", "groupId") VALUES
  (3, 3), (4, 4), (5, 5), (6, 4),
  (1, 1);

-- Etiquetas
INSERT INTO tags (tag, title, "createdAt", "updatedAt") VALUES
  ('onboarding', 'Onboarding', '2026-01-10T09:00:00.000Z', '2026-01-10T09:00:00.000Z'),
  ('engineering', 'Engineering', '2026-01-10T09:00:00.000Z', '2026-01-10T09:00:00.000Z'),
  ('product', 'Product', '2026-01-10T09:00:00.000Z', '2026-01-10T09:00:00.000Z'),
  ('hr', 'Human Resources', '2026-01-10T09:00:00.000Z', '2026-01-10T09:00:00.000Z'),
  ('runbook', 'Runbook', '2026-01-10T09:00:00.000Z', '2026-01-10T09:00:00.000Z'),
  ('legal', 'Legal & Compliance', '2026-01-10T09:00:00.000Z', '2026-01-10T09:00:00.000Z'),
  ('api', 'API', '2026-01-10T09:00:00.000Z', '2026-01-10T09:00:00.000Z'),
  ('security', 'Security', '2026-01-10T09:00:00.000Z', '2026-01-10T09:00:00.000Z');

-- Páginas (render se genera con post-seed)
INSERT INTO pages (path, hash, title, description, "isPrivate", "isPublished", content, render, toc, "contentType", "createdAt", "updatedAt", "editorKey", "localeCode", "authorId", "creatorId", extra) VALUES
('home', 'b29b5d2ce62e55412776ab98f05631e0aa96597b', 'Onnera — Wiki interna', 'Portal de conocimiento corporativo', false, true,
$home$# Bienvenido a Onnera

Wiki interna del equipo. Aquí encontrarás documentación de producto, ingeniería, operaciones y personas.

## Accesos rápidos

| Área | Descripción |
|------|-------------|
| [Onboarding](/onboarding/welcome) | Primeros pasos para nuevas incorporaciones |
| [Ingeniería](/engineering/architecture) | Arquitectura y guías técnicas |
| [Producto](/product/roadmap-2026) | Roadmap y releases |
| [RRHH](/hr/time-off-policy) | Políticas de personas |

## Estado de servicios (demo)

- **API Gateway** — Operativo (99.98% uptime 30d)
- **Panel clientes** — Operativo
- **Pipeline CI** — Degradado (cola builds +12 min)

> Última actualización: mayo 2026 · Mantenedor: Laura Chen
$home$, '', '[]', 'markdown', '2026-01-08T08:00:00.000Z', '2026-05-14T09:00:00.000Z', 'markdown', 'en', 1, 1, '{}'),

('onboarding/welcome', '5ea10af4ab3216a8563281ef45ccb57f3e8c2382', 'Bienvenida — Onboarding', 'Guía de incorporación día 1', false, true,
$pg1$# Bienvenida a Onnera

## Tu primera semana

1. **Día 1** — Accesos (Google Workspace, Slack, VPN, GitHub)
2. **Día 2** — Setup local según [Acceso a sistemas](/onboarding/system-access)
3. **Día 3-5** — Shadowing con tu buddy y primera tarea guiada

## Contactos clave

- **Buddy asignado** — Te lo confirma RRHH el primer día
- **IT** — `it@onnera.local` · canal `#it-help`
- **People** — Elena Vázquez · `people@onnera.local`

## Checklist

- [ ] Firmar política de seguridad
- [ ] Configurar MFA en todos los sistemas
- [ ] Leer [RGPD interno](/legal/gdpr-internal)
$pg1$, '', '[]', 'markdown', '2026-01-12T10:00:00.000Z', '2026-05-01T12:00:00.000Z', 'markdown', 'en', 5, 5, '{}'),

('onboarding/system-access', '938ff7260086c435834aaffdaf12dbb51b18ac52', 'Acceso a sistemas', 'Credenciales, VPN y repositorios', false, true,
$pg2$# Acceso a sistemas

## Cuentas obligatorias

| Sistema | Uso | Solicitud |
|---------|-----|-----------|
| Google Workspace | Email, Drive, Calendar | Automática día 1 |
| Slack | Comunicación | Invitación automática |
| GitHub (`onnera`) | Código | Ticket en `#it-help` |
| VPN WireGuard | Red interna | Portal IT |

## Entorno de desarrollo

```bash
git clone git@github.com:onnera/platform.git
cd platform && nvm use && npm ci
cp .env.example .env
npm run dev
```

## Política de secretos

- Nunca commitear `.env` ni tokens
- Usar **1Password** equipo "Engineering"
- Rotación de claves cada 90 días
$pg2$, '', '[]', 'markdown', '2026-01-14T11:00:00.000Z', '2026-04-20T15:30:00.000Z', 'markdown', 'en', 3, 3, '{}'),

('engineering/architecture', '2a8604232a067930806ef1bb28c376ff874020ca', 'Arquitectura de plataforma', 'Visión técnica del sistema Onnera', false, true,
$pg3$# Arquitectura de plataforma

## Diagrama lógico

```
[Web App] → [API Gateway] → [Auth Service]
                ↓
         [Workflow Engine] → [Workers]
                ↓
    [PostgreSQL]  [Redis]  [S3]
```

## Principios

1. **API-first** — Todo cliente consume REST/GraphQL documentado
2. **Event-driven** — Colas para trabajo asíncrono (informes, emails)
3. **Multi-tenant** — Aislamiento por `organization_id` en capa datos

## Stack principal

- **Backend**: Node.js 22, TypeScript
- **Agentes IA**: Mastra + MCP (DBHub para lectura SQL)
- **DB**: PostgreSQL 16, Redis 7
- **Infra**: Docker Compose (dev), Kubernetes (prod)

Ver también [Guía de APIs](/engineering/api-guidelines).
$pg3$, '', '[]', 'markdown', '2026-02-01T09:00:00.000Z', '2026-05-13T17:00:00.000Z', 'markdown', 'en', 3, 3, '{}'),

('engineering/api-guidelines', 'ad475dac5fb8ca4d771bc0d0c3f8e21f3031f1f9', 'Guía de APIs', 'Convenciones REST y versionado', false, true,
$pg4$# Guía de APIs

## Convenciones REST

- Recursos en plural: `/api/v1/organizations`
- Paginación: `?page=1&limit=50`
- Errores RFC 7807 (`application/problem+json`)

## Versionado

| Versión | Estado | Sunset |
|---------|--------|--------|
| v1 | Mantenimiento | 2026-12-31 |
| v2 | **Actual** | — |

## Autenticación

```http
Authorization: Bearer <jwt>
X-Organization-Id: org_8f2a...
```

## Rate limits

- **Standard**: 1000 req/h por org
- **Enterprise**: 10000 req/h · contactar sales
$pg4$, '', '[]', 'markdown', '2026-02-10T14:00:00.000Z', '2026-05-11T10:00:00.000Z', 'markdown', 'en', 3, 1, '{}'),

('engineering/runbooks/incident-response', 'fe76b47fc3b45ea92340d8639063a0aa4f09630b', 'Runbook — Respuesta a incidentes', 'Procedimiento P1/P2', false, true,
$pg5$# Respuesta a incidentes

## Severidades

| Nivel | Ejemplo | SLA respuesta |
|-------|---------|---------------|
| **P1** | API caída, fuga datos | 15 min |
| **P2** | Degradación >20% usuarios | 1 h |
| **P3** | Bug no bloqueante | Siguiente sprint |

## Pasos P1

1. Abrir canal Slack `#incident-YYYY-MM-DD`
2. Asignar **Incident Commander** (rotación semanal)
3. Publicar status en [status.onnera.io](https://status.onnera.io)
4. Post-mortem en 48h (blameless)

## Contactos on-call

- Semana par: `@oncall-engineering` en PagerDuty
- Escalado: Laura Chen → CTO
$pg5$, '', '[]', 'markdown', '2026-03-01T08:00:00.000Z', '2026-05-14T08:30:00.000Z', 'markdown', 'en', 3, 3, '{}'),

('product/roadmap-2026', 'd93b676ee8071239ec4136fbf88dfac0f4534292', 'Roadmap 2026', 'Prioridades de producto', false, true,
$pg6$# Roadmap 2026

## Q2 2026 — En curso

- [x] Integración MCP para agentes internos
- [ ] Dashboard analytics v2
- [ ] Exportación PDF informes

## Q3 2026

- Workflows visuales (no-code)
- SSO SAML enterprise
- Marketplace de conectores

## Q4 2026

- Mobile app (iOS/Android)
- IA generativa en informes

**Owner**: Marco Ríos · Revisión quincenal en `#product`
$pg6$, '', '[]', 'markdown', '2026-04-01T09:00:00.000Z', '2026-05-12T16:00:00.000Z', 'markdown', 'en', 4, 4, '{}'),

('product/releases/v2-4', 'fde71fb2b425f8eeadcfb15427f91c697c6774ac', 'Release notes v2.4', 'Mayo 2026', false, true,
$pg7$# Release v2.4 — Mayo 2026

## Novedades

- **Agentes Mastra**: soporte MCP DBHub lectura SQL
- **Wiki embebido**: mejoras de búsqueda full-text
- **API v2**: endpoint batch para organizaciones

## Breaking changes

- Deprecado `GET /api/v1/reports/legacy` → usar `/api/v2/reports`

## Métricas post-release

- Adopción v2 API: 34% orgs (objetivo 60% en 8 semanas)
- NPS producto: 42 → 47
$pg7$, '', '[]', 'markdown', '2026-05-01T10:00:00.000Z', '2026-05-14T11:00:00.000Z', 'markdown', 'en', 4, 4, '{}'),

('hr/time-off-policy', '80a0905ce95f5f5388c9ca6c9040cbed2e09dfb1', 'Política de vacaciones', 'Días libres y festivos España', false, true,
$pg8$# Política de vacaciones

## Días anuales

- **22 días laborables** + festivos locales
- Periodo preferente solicitud: Q1 para verano

## Proceso

1. Solicitar en **Factorial** con 15 días de antelación (mín. 5 para urgencias)
2. Aprobación manager → automática en People
3. Bloquear calendario y avisar en Slack `#team`

## Festivos 2026 (sede Barcelona)

- 1 ene, 6 ene, 3 abr, 6 abr, 1 may, 24 jun, 15 ago, 11 sep, 24 sep, 12 oct, 8 dic, 25-26 dic

Contacto: Elena Vázquez · `people@onnera.local`
$pg8$, '', '[]', 'markdown', '2026-02-15T09:00:00.000Z', '2026-04-28T14:00:00.000Z', 'markdown', 'en', 5, 5, '{}'),

('hr/expense-policy', 'b0b1f53c86454abd59efbd1a0469401eb88f2fcf', 'Gastos y viajes', 'Reembolsos y límites', false, true,
$pg9$# Gastos y viajes

## Límites diarios (España)

| Concepto | Límite |
|----------|--------|
| Comida | 25 € |
| Cena (con cliente) | 60 € |
| Taxi/Uber | Factura obligatoria |

## Viajes

- Vuelos: clase turista (&lt; 3h) · business requiere pre-aprobación
- Hotel: hasta 120 €/noche en capitales EU
- Reservar vía **TravelPerk** (cuenta corporativa)

Plazo reembolso: 10 días hábiles tras aprobación en Factorial.
$pg9$, '', '[]', 'markdown', '2026-03-01T09:00:00.000Z', '2026-05-05T11:00:00.000Z', 'markdown', 'en', 5, 5, '{}'),

('sales/crm-playbook', '7b73014f66db833310ffb36cbf1c6f669342e9fa', 'Playbook CRM', 'Proceso comercial B2B', false, true,
$pg10$# Playbook CRM (HubSpot)

## Etapas del pipeline

1. **Lead** — MQL desde marketing
2. **Qualified** — BANT confirmado
3. **Demo** — Con SE asignado
4. **Proposal** — Pricing aprobado por sales ops
5. **Won/Lost** — Cierre &lt; 90 días objetivo

## Plantillas

- Email outreach: carpeta `Templates/Outbound 2026`
- Propuesta estándar: Google Slides `Enterprise Deck v3`

**Cuota Q2**: 420k ARR nuevos · Pablo Núñez (IBERIA)
$pg10$, '', '[]', 'markdown', '2026-03-15T09:00:00.000Z', '2026-05-10T09:00:00.000Z', 'markdown', 'en', 6, 6, '{}'),

('legal/gdpr-internal', '171c0a2b40beff1b3b1905e8c585e26105730936', 'RGPD — Uso interno', 'Tratamiento de datos personales', false, true,
$pg11$# RGPD — Guía interna

## Roles

- **Responsable del tratamiento**: Onnera S.L.
- **DPO**: externo · `dpo@onnera.local`

## Datos de clientes

- Alojamiento EU (Frankfurt)
- Subencargados documentados en anexo DPA
- Retención logs: 90 días · backups: 30 días

## Incidentes de datos

Notificar a DPO en **&lt; 4 horas** · evaluación notificación AEPD en 72h si aplica.

Formulario interno: `#legal-requests`
$pg11$, '', '[]', 'markdown', '2026-01-20T09:00:00.000Z', '2026-05-01T09:00:00.000Z', 'markdown', 'en', 1, 1, '{}');

-- Relación páginas ↔ etiquetas
INSERT INTO "pageTags" ("pageId", "tagId")
SELECT p.id, t.id FROM pages p JOIN tags t ON
  (p.path = 'home' AND t.tag IN ('onboarding')) OR
  (p.path LIKE 'onboarding%' AND t.tag = 'onboarding') OR
  (p.path LIKE 'engineering%' AND t.tag IN ('engineering', 'api', 'runbook', 'security')) OR
  (p.path LIKE 'product%' AND t.tag = 'product') OR
  (p.path LIKE 'hr%' AND t.tag = 'hr') OR
  (p.path LIKE 'sales%' AND t.tag = 'product') OR
  (p.path = 'legal/gdpr-internal' AND t.tag IN ('legal', 'security'));

-- Comentarios
INSERT INTO comments (content, "createdAt", "updatedAt", "pageId", "authorId", render, name, email, ip, "replyTo")
SELECT
  '¿Actualizamos el diagrama con el nuevo servicio de agentes Mastra?',
  '2026-05-12T10:30:00.000Z', '2026-05-12T10:30:00.000Z', p.id, 3,
  '<p>¿Actualizamos el diagrama con el nuevo servicio de agentes Mastra?</p>',
  'Laura Chen', 'laura.chen@onnera.local', '10.0.0.12', 0
FROM pages p WHERE p.path = 'engineering/architecture';

INSERT INTO comments (content, "createdAt", "updatedAt", "pageId", "authorId", render, name, email, ip, "replyTo")
SELECT
  'Sí, lo añado esta semana junto con el enlace al repo onnia-mastra-demo.',
  '2026-05-12T11:05:00.000Z', '2026-05-12T11:05:00.000Z', p.id, 1,
  '<p>Sí, lo añado esta semana junto con el enlace al repo onnia-mastra-demo.</p>',
  'Administrator', 'admin@onnera.local', '10.0.0.1', c.id
FROM pages p, comments c
WHERE p.path = 'engineering/architecture'
  AND c."authorId" = 3
  AND c.content LIKE '%Mastra%'
LIMIT 1;

INSERT INTO comments (content, "createdAt", "updatedAt", "pageId", "authorId", render, name, email, ip, "replyTo")
SELECT
  'Confirmado: 22 días para contratos a tiempo completo en España.',
  '2026-05-08T09:00:00.000Z', '2026-05-08T09:00:00.000Z', p.id, 5,
  '<p>Confirmado: 22 días para contratos a tiempo completo en España.</p>',
  'Elena Vázquez', 'elena.vazquez@onnera.local', '10.0.0.8', 0
FROM pages p WHERE p.path = 'hr/time-off-policy';

COMMIT;
