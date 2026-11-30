export type WorkspaceRole = "admin" | "member"

export interface WorkspaceMembership {
  workspace_id: string
  workspace_name: string
  join_code: string
  role: WorkspaceRole
}

export interface User {
  id: string
  email: string
  full_name: string
  created_at: string
  memberships: WorkspaceMembership[]
}

export interface TokenResponse {
  access_token: string
  token_type: string
}

export interface Workspace {
  id: string
  name: string
  join_code: string
  created_at: string
  my_role: WorkspaceRole | null
}

export interface Member {
  id: string
  user_id: string
  email: string
  full_name: string
  role: WorkspaceRole
  joined_at: string
}

export interface DashboardStats {
  workspace_id: string
  workspace_name: string
  total_members: number
  admin_count: number
  member_count: number
  my_workspaces_count: number
  recent_members: Member[]
}

export type ChatEngine = "openai" | "langgraph"

export interface Conversation {
  id: string
  title: string
  engine: ChatEngine
  created_by_user_id: string | null
  created_by_name: string | null
  created_at: string
  updated_at: string
}

export interface ChatMessage {
  id: string
  role: "user" | "assistant" | "tool" | "system"
  content: string | null
  tool_calls?: { id: string; function: { name: string; arguments: string } }[] | null
  tool_call_id?: string | null
  tool_name?: string | null
  created_at: string
}

export interface ConversationDetail extends Conversation {
  messages: ChatMessage[]
}

export type ChatStreamEvent =
  | { type: "start"; user_message_id: string; title: string }
  | { type: "token"; content: string }
  | { type: "tool_call"; id: string; name: string; arguments: string }
  | { type: "tool_result"; id: string; name: string; content: string }
  | { type: "done"; message_id: string }
  | { type: "error"; message: string }
