import { useEffect, useState } from "react"

import { Button } from "@/components/ui/button"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Input } from "@/components/ui/input"
import { useAuth } from "@/context/AuthContext"
import { api, ApiError } from "@/lib/api"
import type { Workspace } from "@/types"

export function WorkspacePage() {
  const { activeWorkspaceId, refreshUser } = useAuth()
  const [workspace, setWorkspace] = useState<Workspace | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [copied, setCopied] = useState(false)
  const [busy, setBusy] = useState(false)

  async function load() {
    if (!activeWorkspaceId) return
    try {
      setWorkspace(await api.currentWorkspace())
      setError(null)
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Failed to load workspace")
    }
  }

  useEffect(() => {
    void load()
  }, [activeWorkspaceId])

  async function copyCode() {
    if (!workspace?.join_code) return
    await navigator.clipboard.writeText(workspace.join_code)
    setCopied(true)
    setTimeout(() => setCopied(false), 1500)
  }

  async function regenerate() {
    setBusy(true)
    try {
      const ws = await api.regenerateJoinCode()
      setWorkspace(ws)
      await refreshUser()
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Failed to regenerate code")
    } finally {
      setBusy(false)
    }
  }

  if (!workspace) {
    return <p className="text-muted-foreground">{error ?? "Loading workspace…"}</p>
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight" data-testid="workspace-heading">
          Workspace
        </h1>
        <p className="text-muted-foreground">Invite others with the alphanumeric join code</p>
      </div>

      <Card className="max-w-xl">
        <CardHeader>
          <CardTitle>{workspace.name}</CardTitle>
          <CardDescription>
            Share this code so teammates can join from the sidebar. New joiners become members.
          </CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          {error ? <p className="text-sm text-destructive">{error}</p> : null}
          <div className="flex gap-2">
            <Input
              readOnly
              value={workspace.join_code}
              className="font-mono tracking-widest"
              data-testid="join-code-field"
            />
            <Button type="button" variant="secondary" onClick={() => void copyCode()} data-testid="copy-join-code">
              {copied ? "Copied" : "Copy"}
            </Button>
          </div>
          <Button type="button" variant="outline" disabled={busy} onClick={() => void regenerate()}>
            {busy ? "Regenerating…" : "Regenerate join code"}
          </Button>
        </CardContent>
      </Card>
    </div>
  )
}
