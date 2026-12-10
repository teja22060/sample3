import fs from "node:fs"
import path from "node:path"
import { fileURLToPath } from "node:url"

const __dirname = path.dirname(fileURLToPath(import.meta.url))
const saveAdminToken =
  "const j=pm.response.json(); pm.environment.set('adminToken', j.access_token);"
const saveMemberToken =
  "const j=pm.response.json(); pm.environment.set('memberToken', j.access_token);"
const saveWorkspaceFromMe =
  "const u=pm.response.json(); const m=u.memberships.find(x=>x.workspace_name==='Acme Inc')||u.memberships[0]; pm.environment.set('workspaceId', m.workspace_id);"

const collection = {
  info: {
    name: "Workspace Auth API",
    schema: "https://schema.getpostman.com/json/collection/v2.1.0/collection.json",
  },
  item: [
    {
      name: "Setup",
      item: [
        {
          name: "Login Admin",
          event: [
            {
              listen: "test",
              script: {
                exec: [saveAdminToken, "pm.test('Login admin', () => pm.response.to.have.status(200));"],
              },
            },
          ],
          request: {
            method: "POST",
            header: [{ key: "Content-Type", value: "application/json" }],
            body: {
              mode: "raw",
              raw: JSON.stringify({ email: "{{adminEmail}}", password: "{{password}}" }),
            },
            url: "{{apiBaseUrl}}/api/auth/login",
          },
        },
        {
          name: "Login Member",
          event: [
            {
              listen: "test",
              script: {
                exec: [saveMemberToken, "pm.test('Login member', () => pm.response.to.have.status(200));"],
              },
            },
          ],
          request: {
            method: "POST",
            header: [{ key: "Content-Type", value: "application/json" }],
            body: {
              mode: "raw",
              raw: JSON.stringify({ email: "{{memberEmail}}", password: "{{password}}" }),
            },
            url: "{{apiBaseUrl}}/api/auth/login",
          },
        },
        {
          name: "Me Admin (workspace id)",
          event: [
            {
              listen: "test",
              script: {
                exec: [saveWorkspaceFromMe, "pm.test('Me admin', () => pm.response.to.have.status(200));"],
              },
            },
          ],
          request: {
            method: "GET",
            header: [{ key: "Authorization", value: "Bearer {{adminToken}}" }],
            url: "{{apiBaseUrl}}/api/auth/me",
          },
        },
      ],
    },
    {
      name: "Auth",
      item: [
        {
          name: "Me",
          event: [{ listen: "test", script: { exec: ["pm.test('Me', () => pm.response.to.have.status(200));"] } }],
          request: {
            method: "GET",
            header: [{ key: "Authorization", value: "Bearer {{adminToken}}" }],
            url: "{{apiBaseUrl}}/api/auth/me",
          },
        },
        {
          name: "Login wrong password",
          event: [
            { listen: "test", script: { exec: ["pm.test('Unauthorized', () => pm.response.to.have.status(401));"] } },
          ],
          request: {
            method: "POST",
            header: [{ key: "Content-Type", value: "application/json" }],
            body: {
              mode: "raw",
              raw: JSON.stringify({ email: "{{adminEmail}}", password: "bad" }),
            },
            url: "{{apiBaseUrl}}/api/auth/login",
          },
        },
        {
          name: "Register duplicate email",
          event: [{ listen: "test", script: { exec: ["pm.test('Bad request', () => pm.response.to.have.status(400));"] } }],
          request: {
            method: "POST",
            header: [{ key: "Content-Type", value: "application/json" }],
            body: {
              mode: "raw",
              raw: JSON.stringify({
                email: "{{adminEmail}}",
                password: "Test@1234",
                full_name: "Dup",
              }),
            },
            url: "{{apiBaseUrl}}/api/auth/register",
          },
        },
      ],
    },
    {
      name: "Workspaces",
      item: [
        {
          name: "List workspaces",
          event: [{ listen: "test", script: { exec: ["pm.test('List', () => pm.response.to.have.status(200));"] } }],
          request: {
            method: "GET",
            header: [{ key: "Authorization", value: "Bearer {{adminToken}}" }],
            url: "{{apiBaseUrl}}/api/workspaces",
          },
        },
        {
          name: "Current workspace",
          event: [
            {
              listen: "test",
              script: {
                exec: [
                  "pm.test('Current', () => pm.response.to.have.status(200));",
                  "pm.expect(pm.response.json().join_code).to.be.a('string');",
                ],
              },
            },
          ],
          request: {
            method: "GET",
            header: [
              { key: "Authorization", value: "Bearer {{adminToken}}" },
              { key: "X-Workspace-Id", value: "{{workspaceId}}" },
            ],
            url: "{{apiBaseUrl}}/api/workspaces/current",
          },
        },
        {
          name: "Create workspace",
          event: [{ listen: "test", script: { exec: ["pm.test('Created', () => pm.response.to.have.status(201));"] } }],
          request: {
            method: "POST",
            header: [
              { key: "Authorization", value: "Bearer {{adminToken}}" },
              { key: "Content-Type", value: "application/json" },
            ],
            body: { mode: "raw", raw: JSON.stringify({ name: "Postman WS" }) },
            url: "{{apiBaseUrl}}/api/workspaces",
          },
        },
        {
          name: "Join invalid code",
          event: [
            { listen: "test", script: { exec: ["pm.test('Not found', () => pm.response.to.have.status(404));"] } },
          ],
          request: {
            method: "POST",
            header: [
              { key: "Authorization", value: "Bearer {{memberToken}}" },
              { key: "Content-Type", value: "application/json" },
            ],
            body: { mode: "raw", raw: JSON.stringify({ join_code: "INVALID1" }) },
            url: "{{apiBaseUrl}}/api/workspaces/join",
          },
        },
        {
          name: "Regenerate join code (admin)",
          event: [
            { listen: "test", script: { exec: ["pm.test('Regenerate', () => pm.response.to.have.status(200));"] } },
          ],
          request: {
            method: "POST",
            header: [
              { key: "Authorization", value: "Bearer {{adminToken}}" },
              { key: "X-Workspace-Id", value: "{{workspaceId}}" },
            ],
            url: "{{apiBaseUrl}}/api/workspaces/current/regenerate-join-code",
          },
        },
        {
          name: "Regenerate join code (member forbidden)",
          event: [
            { listen: "test", script: { exec: ["pm.test('Forbidden', () => pm.response.to.have.status(403));"] } },
          ],
          request: {
            method: "POST",
            header: [
              { key: "Authorization", value: "Bearer {{memberToken}}" },
              { key: "X-Workspace-Id", value: "{{workspaceId}}" },
            ],
            url: "{{apiBaseUrl}}/api/workspaces/current/regenerate-join-code",
          },
        },
      ],
    },
    {
      name: "Members",
      item: [
        {
          name: "List members (admin)",
          event: [
            {
              listen: "test",
              script: {
                exec: [
                  "pm.test('Members', () => pm.response.to.have.status(200));",
                  "const rows=pm.response.json(); if(rows.length) pm.environment.set('memberRowId', rows[0].id);",
                ],
              },
            },
          ],
          request: {
            method: "GET",
            header: [
              { key: "Authorization", value: "Bearer {{adminToken}}" },
              { key: "X-Workspace-Id", value: "{{workspaceId}}" },
            ],
            url: "{{apiBaseUrl}}/api/members",
          },
        },
        {
          name: "List members (member forbidden)",
          event: [
            { listen: "test", script: { exec: ["pm.test('Forbidden', () => pm.response.to.have.status(403));"] } },
          ],
          request: {
            method: "GET",
            header: [
              { key: "Authorization", value: "Bearer {{memberToken}}" },
              { key: "X-Workspace-Id", value: "{{workspaceId}}" },
            ],
            url: "{{apiBaseUrl}}/api/members",
          },
        },
      ],
    },
    {
      name: "Dashboard",
      item: [
        {
          name: "Stats",
          event: [
            {
              listen: "test",
              script: {
                exec: [
                  "pm.test('Stats', () => pm.response.to.have.status(200));",
                  "pm.expect(pm.response.json().total_members).to.be.above(0);",
                ],
              },
            },
          ],
          request: {
            method: "GET",
            header: [
              { key: "Authorization", value: "Bearer {{adminToken}}" },
              { key: "X-Workspace-Id", value: "{{workspaceId}}" },
            ],
            url: "{{apiBaseUrl}}/api/dashboard/stats",
          },
        },
      ],
    },
    {
      name: "Chat",
      item: [
        {
          name: "Create conversation openai",
          event: [
            {
              listen: "test",
              script: {
                exec: [
                  "pm.test('Created', () => pm.response.to.have.status(201));",
                  "pm.environment.set('conversationId', pm.response.json().id);",
                ],
              },
            },
          ],
          request: {
            method: "POST",
            header: [
              { key: "Authorization", value: "Bearer {{adminToken}}" },
              { key: "X-Workspace-Id", value: "{{workspaceId}}" },
              { key: "Content-Type", value: "application/json" },
            ],
            body: {
              mode: "raw",
              raw: JSON.stringify({ engine: "openai", title: "Newman Chat" }),
            },
            url: "{{apiBaseUrl}}/api/chat/conversations",
          },
        },
        {
          name: "Get conversation",
          event: [{ listen: "test", script: { exec: ["pm.test('Get', () => pm.response.to.have.status(200));"] } }],
          request: {
            method: "GET",
            header: [
              { key: "Authorization", value: "Bearer {{adminToken}}" },
              { key: "X-Workspace-Id", value: "{{workspaceId}}" },
            ],
            url: "{{apiBaseUrl}}/api/chat/conversations/{{conversationId}}",
          },
        },
        {
          name: "Patch conversation",
          event: [{ listen: "test", script: { exec: ["pm.test('Patch', () => pm.response.to.have.status(200));"] } }],
          request: {
            method: "PATCH",
            header: [
              { key: "Authorization", value: "Bearer {{adminToken}}" },
              { key: "X-Workspace-Id", value: "{{workspaceId}}" },
              { key: "Content-Type", value: "application/json" },
            ],
            body: { mode: "raw", raw: JSON.stringify({ title: "Renamed Newman" }) },
            url: "{{apiBaseUrl}}/api/chat/conversations/{{conversationId}}",
          },
        },
        {
          name: "Post message (stream)",
          event: [
            {
              listen: "test",
              script: {
                exec: [
                  "pm.test('Stream or OpenAI unavailable', () => pm.expect(pm.response.code).to.be.oneOf([200, 503]));",
                ],
              },
            },
          ],
          request: {
            method: "POST",
            header: [
              { key: "Authorization", value: "Bearer {{adminToken}}" },
              { key: "X-Workspace-Id", value: "{{workspaceId}}" },
              { key: "Content-Type", value: "application/json" },
            ],
            body: { mode: "raw", raw: JSON.stringify({ content: "ping" }) },
            url: "{{apiBaseUrl}}/api/chat/conversations/{{conversationId}}/messages",
          },
        },
        {
          name: "Create conversation langgraph",
          event: [
            { listen: "test", script: { exec: ["pm.test('Created LG', () => pm.response.to.have.status(201));"] } },
          ],
          request: {
            method: "POST",
            header: [
              { key: "Authorization", value: "Bearer {{adminToken}}" },
              { key: "X-Workspace-Id", value: "{{workspaceId}}" },
              { key: "Content-Type", value: "application/json" },
            ],
            body: { mode: "raw", raw: JSON.stringify({ engine: "langgraph" }) },
            url: "{{apiBaseUrl}}/api/chat/conversations",
          },
        },
        {
          name: "Delete conversation",
          event: [
            { listen: "test", script: { exec: ["pm.test('Deleted', () => pm.response.to.have.status(204));"] } },
          ],
          request: {
            method: "DELETE",
            header: [
              { key: "Authorization", value: "Bearer {{adminToken}}" },
              { key: "X-Workspace-Id", value: "{{workspaceId}}" },
            ],
            url: "{{apiBaseUrl}}/api/chat/conversations/{{conversationId}}",
          },
        },
        {
          name: "List tools",
          event: [{ listen: "test", script: { exec: ["pm.test('Tools', () => pm.response.to.have.status(200));"] } }],
          request: {
            method: "GET",
            header: [
              { key: "Authorization", value: "Bearer {{adminToken}}" },
              { key: "X-Workspace-Id", value: "{{workspaceId}}" },
            ],
            url: "{{apiBaseUrl}}/api/chat/tools?engine=openai",
          },
        },
      ],
    },
    {
      name: "Security",
      item: [
        {
          name: "Health",
          event: [{ listen: "test", script: { exec: ["pm.test('Health', () => pm.response.to.have.status(200));"] } }],
          request: { method: "GET", url: "{{apiBaseUrl}}/api/health" },
        },
        {
          name: "Dashboard no token",
          event: [
            { listen: "test", script: { exec: ["pm.test('Unauthorized', () => pm.response.to.have.status(401));"] } },
          ],
          request: {
            method: "GET",
            header: [{ key: "X-Workspace-Id", value: "{{workspaceId}}" }],
            url: "{{apiBaseUrl}}/api/dashboard/stats",
          },
        },
        {
          name: "Dashboard wrong workspace",
          event: [
            {
              listen: "test",
              script: {
                exec: [
                  "pm.test('Forbidden or not found', () => pm.expect(pm.response.code).to.be.oneOf([403,404]));",
                ],
              },
            },
          ],
          request: {
            method: "GET",
            header: [
              { key: "Authorization", value: "Bearer {{memberToken}}" },
              { key: "X-Workspace-Id", value: "00000000-0000-0000-0000-000000000099" },
            ],
            url: "{{apiBaseUrl}}/api/dashboard/stats",
          },
        },
      ],
    },
  ],
}

fs.writeFileSync(
  path.join(__dirname, "workspace-auth.postman_collection.json"),
  JSON.stringify(collection, null, 2),
)
console.log("Collection written")