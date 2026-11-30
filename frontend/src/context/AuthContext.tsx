import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from "react"

import {
  api,
  clearActiveWorkspaceId,
  clearToken,
  getActiveWorkspaceId,
  getToken,
  setActiveWorkspaceId,
  setToken,
} from "@/lib/api"
import type { User, WorkspaceMembership, WorkspaceRole } from "@/types"

interface AuthContextValue {
  user: User | null
  loading: boolean
  activeWorkspaceId: string | null
  activeMembership: WorkspaceMembership | null
  role: WorkspaceRole | null
  isAdmin: boolean
  login: (email: string, password: string) => Promise<void>
  register: (payload: {
    email: string
    password: string
    full_name: string
    workspace_name?: string
  }) => Promise<void>
  logout: () => void
  refreshUser: () => Promise<void>
  setWorkspace: (workspaceId: string) => void
}

const AuthContext = createContext<AuthContextValue | null>(null)

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null)
  const [loading, setLoading] = useState(true)
  const [activeWorkspaceId, setActiveWs] = useState<string | null>(getActiveWorkspaceId())

  const refreshUser = useCallback(async () => {
    const token = getToken()
    if (!token) {
      setUser(null)
      setLoading(false)
      return
    }
    const me = await api.me()
    setUser(me)
    const stored = getActiveWorkspaceId()
    const stillValid = me.memberships.some((m) => m.workspace_id === stored)
    if (!stillValid && me.memberships.length > 0) {
      const first = me.memberships[0].workspace_id
      setActiveWorkspaceId(first)
      setActiveWs(first)
    } else if (stored) {
      setActiveWs(stored)
    }
    setLoading(false)
  }, [])

  useEffect(() => {
    refreshUser().catch(() => {
      clearToken()
      clearActiveWorkspaceId()
      setUser(null)
      setLoading(false)
    })
  }, [refreshUser])

  const login = useCallback(
    async (email: string, password: string) => {
      const { access_token } = await api.login(email, password)
      setToken(access_token)
      setLoading(true)
      await refreshUser()
    },
    [refreshUser],
  )

  const register = useCallback(
    async (payload: {
      email: string
      password: string
      full_name: string
      workspace_name?: string
    }) => {
      const { access_token } = await api.register(payload)
      setToken(access_token)
      setLoading(true)
      await refreshUser()
    },
    [refreshUser],
  )

  const logout = useCallback(() => {
    clearToken()
    clearActiveWorkspaceId()
    setUser(null)
    setActiveWs(null)
  }, [])

  const setWorkspace = useCallback((workspaceId: string) => {
    setActiveWorkspaceId(workspaceId)
    setActiveWs(workspaceId)
  }, [])

  const activeMembership = useMemo(
    () => user?.memberships.find((m) => m.workspace_id === activeWorkspaceId) ?? null,
    [user, activeWorkspaceId],
  )

  const value = useMemo<AuthContextValue>(
    () => ({
      user,
      loading,
      activeWorkspaceId,
      activeMembership,
      role: activeMembership?.role ?? null,
      isAdmin: activeMembership?.role === "admin",
      login,
      register,
      logout,
      refreshUser,
      setWorkspace,
    }),
    [
      user,
      loading,
      activeWorkspaceId,
      activeMembership,
      login,
      register,
      logout,
      refreshUser,
      setWorkspace,
    ],
  )

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>
}

export function useAuth() {
  const ctx = useContext(AuthContext)
  if (!ctx) throw new Error("useAuth must be used within AuthProvider")
  return ctx
}
