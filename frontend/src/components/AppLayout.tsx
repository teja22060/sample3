import {
  ChevronDown,
  LayoutDashboard,
  LogOut,
  MessageSquare,
  Workflow,
  Plus,
  Settings2,
  Users,
} from "lucide-react"
import { useState, type FormEvent } from "react"
import { NavLink, Outlet, useLocation, useNavigate } from "react-router-dom"

import { Avatar, AvatarFallback } from "@/components/ui/avatar"
import { Button } from "@/components/ui/button"
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Separator } from "@/components/ui/separator"
import { useAuth } from "@/context/AuthContext"
import { api, ApiError } from "@/lib/api"
import { cn } from "@/lib/utils"

export function AppLayout() {
  const { user, activeMembership, isAdmin, setWorkspace, logout, refreshUser } = useAuth()
  const navigate = useNavigate()
  const isChat = /^\/(chat|langgraph)/.test(useLocation().pathname)
  const [createName, setCreateName] = useState("")
  const [joinCode, setJoinCode] = useState("")
  const [busy, setBusy] = useState(false)
  const [msg, setMsg] = useState<string | null>(null)

  const initials =
    user?.full_name
      ?.split(" ")
      .map((p) => p[0])
      .join("")
      .slice(0, 2)
      .toUpperCase() || "U"

  async function handleCreate(e: FormEvent) {
    e.preventDefault()
    if (!createName.trim()) return
    setBusy(true)
    setMsg(null)
    try {
      const ws = await api.createWorkspace(createName.trim())
      setWorkspace(ws.id)
      setCreateName("")
      await refreshUser()
      navigate("/dashboard")
    } catch (err) {
      setMsg(err instanceof ApiError ? err.message : "Failed to create workspace")
    } finally {
      setBusy(false)
    }
  }

  async function handleJoin(e: FormEvent) {
    e.preventDefault()
    if (!joinCode.trim()) return
    setBusy(true)
    setMsg(null)
    try {
      const ws = await api.joinWorkspace(joinCode.trim())
      setWorkspace(ws.id)
      setJoinCode("")
      await refreshUser()
      navigate("/dashboard")
    } catch (err) {
      setMsg(err instanceof ApiError ? err.message : "Failed to join workspace")
    } finally {
      setBusy(false)
    }
  }

  function onLogout() {
    logout()
    navigate("/login")
  }

  const navClass = ({ isActive }: { isActive: boolean }) =>
    cn(
      "flex items-center gap-2 rounded-md px-3 py-2 text-sm transition-colors",
      isActive
        ? "bg-sidebar-accent text-sidebar-accent-foreground font-medium"
        : "text-sidebar-foreground/80 hover:bg-sidebar-accent/60",
    )

  return (
    <div className="flex h-svh bg-background">
      <aside className="flex w-64 shrink-0 flex-col overflow-y-auto border-r border-sidebar-border bg-sidebar text-sidebar-foreground">
        <div className="space-y-3 p-4">
          <DropdownMenu>
            <DropdownMenuTrigger asChild>
              <Button variant="outline" className="w-full justify-between bg-background" data-testid="workspace-switcher">
                <span className="truncate">{activeMembership?.workspace_name ?? "Select workspace"}</span>
                <ChevronDown className="size-4 opacity-60" />
              </Button>
            </DropdownMenuTrigger>
            <DropdownMenuContent className="w-56" align="start">
              <DropdownMenuLabel>Workspaces</DropdownMenuLabel>
              <DropdownMenuSeparator />
              {user?.memberships.map((m) => (
                <DropdownMenuItem key={m.workspace_id} onClick={() => setWorkspace(m.workspace_id)}>
                  <span className="flex-1 truncate">{m.workspace_name}</span>
                  <span className="text-xs text-muted-foreground">{m.role}</span>
                </DropdownMenuItem>
              ))}
            </DropdownMenuContent>
          </DropdownMenu>

          <form className="space-y-2" onSubmit={handleCreate}>
            <Label className="text-xs text-muted-foreground">Quick create</Label>
            <div className="flex gap-2">
              <Input
                placeholder="New workspace"
                data-testid="create-workspace-input"
                value={createName}
                onChange={(e) => setCreateName(e.target.value)}
              />
              <Button type="submit" size="icon" disabled={busy} aria-label="Create workspace">
                <Plus className="size-4" />
              </Button>
            </div>
          </form>

          <form className="space-y-2" onSubmit={handleJoin}>
            <Label className="text-xs text-muted-foreground">Join with code</Label>
            <Input
              placeholder="ABCDEF12"
              data-testid="join-code-input"
              value={joinCode}
              onChange={(e) => setJoinCode(e.target.value.toUpperCase())}
            />
            <Button type="submit" variant="secondary" className="w-full" disabled={busy} data-testid="join-workspace-submit">
              Join workspace
            </Button>
          </form>
          {msg ? (
            <p className="text-xs text-destructive" data-testid="shell-error">
              {msg}
            </p>
          ) : null}
        </div>

        <Separator />

        <nav className="flex flex-1 flex-col gap-1 p-3" data-testid="app-nav">
          <NavLink to="/dashboard" className={navClass} data-testid="nav-dashboard">
            <LayoutDashboard className="size-4" />
            Dashboard
          </NavLink>
          <NavLink to="/chat" className={navClass} data-testid="nav-chat-openai">
            <MessageSquare className="size-4" />
            Chat · OpenAI
          </NavLink>
          <NavLink to="/langgraph" className={navClass} data-testid="nav-chat-langgraph">
            <Workflow className="size-4" />
            Chat · LangGraph
          </NavLink>
          {isAdmin ? (
            <>
              <NavLink to="/users" className={navClass} data-testid="nav-users">
                <Users className="size-4" />
                Users
              </NavLink>
              <NavLink to="/workspace" className={navClass} data-testid="nav-workspace">
                <Settings2 className="size-4" />
                Workspace
              </NavLink>
            </>
          ) : null}
        </nav>

        <div className="border-t border-sidebar-border p-3">
          <div className="flex items-center gap-3 rounded-md p-2">
            <Avatar className="size-9">
              <AvatarFallback>{initials}</AvatarFallback>
            </Avatar>
            <div className="min-w-0 flex-1">
              <p className="truncate text-sm font-medium">{user?.full_name}</p>
              <p className="truncate text-xs text-muted-foreground">{user?.email}</p>
            </div>
          </div>
        </div>
      </aside>

      <div className="flex min-w-0 flex-1 flex-col">
        <header className="flex h-14 items-center justify-between border-b bg-card px-4">
          <div className="text-sm text-muted-foreground">
            {activeMembership?.workspace_name ?? "Workspace"}
            {activeMembership ? (
              <span className="ml-2 rounded bg-secondary px-2 py-0.5 text-xs capitalize text-secondary-foreground">
                {activeMembership.role}
              </span>
            ) : null}
          </div>
          <DropdownMenu>
            <DropdownMenuTrigger asChild>
              <Button variant="ghost" size="icon" className="rounded-full" aria-label="Profile menu" data-testid="profile-menu">
                <Avatar className="size-8">
                  <AvatarFallback>{initials}</AvatarFallback>
                </Avatar>
              </Button>
            </DropdownMenuTrigger>
            <DropdownMenuContent align="end">
              <DropdownMenuLabel>
                <div className="flex flex-col">
                  <span>{user?.full_name}</span>
                  <span className="text-xs font-normal text-muted-foreground">{user?.email}</span>
                </div>
              </DropdownMenuLabel>
              <DropdownMenuSeparator />
              <DropdownMenuItem onClick={onLogout} data-testid="logout">
                <LogOut className="size-4" />
                Logout
              </DropdownMenuItem>
            </DropdownMenuContent>
          </DropdownMenu>
        </header>
        <main className={cn("flex-1 min-h-0", isChat ? "overflow-hidden" : "overflow-auto p-6")}>
          <Outlet />
        </main>
      </div>
    </div>
  )
}
