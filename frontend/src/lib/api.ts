import type {
  ChatEngine,
  ChatStreamEvent,
  Conversation,
  ConversationDetail,
  DashboardStats,
  Member,
  TokenResponse,
  User,
  Workspace,
  WorkspaceRole,
} from "@/types"

const API_URL = import.meta.env.VITE_API_URL || "http://localhost:8000"

const TOKEN_KEY = "wa_token"
const WORKSPACE_KEY = "wa_workspace_id"

export function getToken(): string | null {
  return localStorage.getItem(TOKEN_KEY)
}

export function setToken(token: string) {
  localStorage.setItem(TOKEN_KEY, token)
}

export function clearToken() {
  localStorage.removeItem(TOKEN_KEY)
}

export function getActiveWorkspaceId(): string | null {
  return localStorage.getItem(WORKSPACE_KEY)
}

export function setActiveWorkspaceId(id: string) {
  localStorage.setItem(WORKSPACE_KEY, id)
}

export function clearActiveWorkspaceId() {
  localStorage.removeItem(WORKSPACE_KEY)
}

export class ApiError extends Error {
  status: number

  constructor(status: number, message: string) {
    super(message)
    this.status = status
  }
}

async function request<T>(
  path: string,
  options: RequestInit = {},
  withWorkspace = false,
): Promise<T> {
  const headers = new Headers(options.headers)
  if (!headers.has("Content-Type") && options.body) {
    headers.set("Content-Type", "application/json")
  }
  const token = getToken()
  if (token) {
    headers.set("Authorization", `Bearer ${token}`)
  }
  if (withWorkspace) {
    const ws = getActiveWorkspaceId()
    if (ws) headers.set("X-Workspace-Id", ws)
  }

  const res = await fetch(`${API_URL}${path}`, { ...options, headers })
  if (res.status === 401) {
    clearToken()
    clearActiveWorkspaceId()
    if (!window.location.pathname.startsWith("/login") && !window.location.pathname.startsWith("/register")) {
      window.location.href = "/login"
    }
    throw new ApiError(401, "Unauthorized")
  }

  if (!res.ok) {
    let detail = res.statusText
    try {
      const data = await res.json()
      detail = typeof data.detail === "string" ? data.detail : JSON.stringify(data.detail)
    } catch {
      /* ignore */
    }
    throw new ApiError(res.status, detail)
  }

  if (res.status === 204) {
    return undefined as T
  }
  return res.json() as Promise<T>
}

export const api = {
  login(email: string, password: string) {
    return request<TokenResponse>("/api/auth/login", {
      method: "POST",
      body: JSON.stringify({ email, password }),
    })
  },
  register(payload: {
    email: string
    password: string
    full_name: string
    workspace_name?: string
  }) {
    return request<TokenResponse>("/api/auth/register", {
      method: "POST",
      body: JSON.stringify(payload),
    })
  },
  me() {
    return request<User>("/api/auth/me")
  },
  listWorkspaces() {
    return request<Workspace[]>("/api/workspaces")
  },
  createWorkspace(name: string) {
    return request<Workspace>("/api/workspaces", {
      method: "POST",
      body: JSON.stringify({ name }),
    })
  },
  joinWorkspace(join_code: string) {
    return request<Workspace>("/api/workspaces/join", {
      method: "POST",
      body: JSON.stringify({ join_code }),
    })
  },
  currentWorkspace() {
    return request<Workspace>("/api/workspaces/current", {}, true)
  },
  regenerateJoinCode() {
    return request<Workspace>("/api/workspaces/current/regenerate-join-code", { method: "POST" }, true)
  },
  listMembers() {
    return request<Member[]>("/api/members", {}, true)
  },
  updateMemberRole(memberId: string, role: WorkspaceRole) {
    return request<Member>(
      `/api/members/${memberId}`,
      { method: "PUT", body: JSON.stringify({ role }) },
      true,
    )
  },
  removeMember(memberId: string) {
    return request<void>(`/api/members/${memberId}`, { method: "DELETE" }, true)
  },
  dashboardStats() {
    return request<DashboardStats>("/api/dashboard/stats", {}, true)
  },
  listConversations(engine: ChatEngine) {
    return request<Conversation[]>(`/api/chat/conversations?engine=${engine}`, {}, true)
  },
  createConversation(engine: ChatEngine, title?: string) {
    return request<Conversation>(
      "/api/chat/conversations",
      { method: "POST", body: JSON.stringify({ title: title ?? null, engine }) },
      true,
    )
  },
  getConversation(id: string) {
    return request<ConversationDetail>(`/api/chat/conversations/${id}`, {}, true)
  },
  renameConversation(id: string, title: string) {
    return request<Conversation>(
      `/api/chat/conversations/${id}`,
      { method: "PATCH", body: JSON.stringify({ title }) },
      true,
    )
  },
  deleteConversation(id: string) {
    return request<void>(`/api/chat/conversations/${id}`, { method: "DELETE" }, true)
  },
}

/** POST a message and read the SSE reply, calling onEvent for each event. */
export async function streamChatMessage(
  conversationId: string,
  content: string,
  onEvent: (event: ChatStreamEvent) => void,
  signal?: AbortSignal,
): Promise<void> {
  const headers: Record<string, string> = { "Content-Type": "application/json" }
  const token = getToken()
  if (token) headers.Authorization = `Bearer ${token}`
  const ws = getActiveWorkspaceId()
  if (ws) headers["X-Workspace-Id"] = ws

  const res = await fetch(`${API_URL}/api/chat/conversations/${conversationId}/messages`, {
    method: "POST",
    headers,
    body: JSON.stringify({ content }),
    signal,
  })
  if (res.status === 401) {
    clearToken()
    clearActiveWorkspaceId()
    window.location.href = "/login"
    throw new ApiError(401, "Unauthorized")
  }
  if (!res.ok || !res.body) {
    let detail = res.statusText
    try {
      const data = await res.json()
      detail = typeof data.detail === "string" ? data.detail : JSON.stringify(data.detail)
    } catch {
      /* ignore */
    }
    throw new ApiError(res.status, detail)
  }

  const reader = res.body.getReader()
  const decoder = new TextDecoder()
  let buffer = ""
  for (;;) {
    const { value, done } = await reader.read()
    if (done) break
    buffer += decoder.decode(value, { stream: true })
    let sep: number
    while ((sep = buffer.indexOf("\n\n")) !== -1) {
      const frame = buffer.slice(0, sep)
      buffer = buffer.slice(sep + 2)
      const data = frame
        .split("\n")
        .filter((l) => l.startsWith("data:"))
        .map((l) => l.slice(5).trimStart())
        .join("\n")
      if (!data) continue
      try {
        onEvent(JSON.parse(data) as ChatStreamEvent)
      } catch {
        /* ignore malformed frame */
      }
    }
  }
}
