import { useEffect, useState } from "react"

import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table"
import { useAuth } from "@/context/AuthContext"
import { api, ApiError } from "@/lib/api"
import type { Member, WorkspaceRole } from "@/types"

export function UsersPage() {
  const { activeWorkspaceId, user } = useAuth()
  const [members, setMembers] = useState<Member[]>([])
  const [error, setError] = useState<string | null>(null)
  const [busyId, setBusyId] = useState<string | null>(null)

  async function load() {
    if (!activeWorkspaceId) return
    setError(null)
    try {
      setMembers(await api.listMembers())
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Failed to load members")
    }
  }

  useEffect(() => {
    void load()
  }, [activeWorkspaceId])

  async function setRole(member: Member, role: WorkspaceRole) {
    setBusyId(member.id)
    try {
      await api.updateMemberRole(member.id, role)
      await load()
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Failed to update role")
    } finally {
      setBusyId(null)
    }
  }

  async function remove(member: Member) {
    setBusyId(member.id)
    try {
      await api.removeMember(member.id)
      await load()
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Failed to remove member")
    } finally {
      setBusyId(null)
    }
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight" data-testid="users-heading">
          Users
        </h1>
        <p className="text-muted-foreground">Manage workspace members and roles (admin only)</p>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Workspace members</CardTitle>
          <CardDescription>Promote members to admin or demote admins as needed</CardDescription>
        </CardHeader>
        <CardContent>
          {error ? <p className="mb-4 text-sm text-destructive">{error}</p> : null}
          <Table data-testid="members-table">
            <TableHeader>
              <TableRow>
                <TableHead>Name</TableHead>
                <TableHead>Email</TableHead>
                <TableHead>Role</TableHead>
                <TableHead>Joined</TableHead>
                <TableHead className="text-right">Actions</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {members.map((m) => (
                <TableRow key={m.id}>
                  <TableCell className="font-medium">
                    {m.full_name}
                    {m.user_id === user?.id ? (
                      <Badge className="ml-2" variant="secondary">
                        you
                      </Badge>
                    ) : null}
                  </TableCell>
                  <TableCell>{m.email}</TableCell>
                  <TableCell className="capitalize">{m.role}</TableCell>
                  <TableCell>{new Date(m.joined_at).toLocaleDateString()}</TableCell>
                  <TableCell className="space-x-2 text-right">
                    {m.role === "member" ? (
                      <Button
                        size="sm"
                        variant="secondary"
                        disabled={busyId === m.id}
                        onClick={() => void setRole(m, "admin")}
                      >
                        Make admin
                      </Button>
                    ) : (
                      <Button
                        size="sm"
                        variant="outline"
                        disabled={busyId === m.id || m.user_id === user?.id}
                        onClick={() => void setRole(m, "member")}
                      >
                        Make member
                      </Button>
                    )}
                    <Button
                      size="sm"
                      variant="destructive"
                      disabled={busyId === m.id || m.user_id === user?.id}
                      onClick={() => void remove(m)}
                    >
                      Remove
                    </Button>
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </CardContent>
      </Card>
    </div>
  )
}
