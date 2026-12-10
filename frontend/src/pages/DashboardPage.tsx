import { useEffect, useState } from "react"
import { Users, Shield, UserRound, Building2 } from "lucide-react"

import { Badge } from "@/components/ui/badge"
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
import type { DashboardStats } from "@/types"

export function DashboardPage() {
  const { activeWorkspaceId } = useAuth()
  const [stats, setStats] = useState<DashboardStats | null>(null)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    if (!activeWorkspaceId) return
    let cancelled = false
    setError(null)
    api
      .dashboardStats()
      .then((data) => {
        if (!cancelled) setStats(data)
      })
      .catch((err) => {
        if (!cancelled) setError(err instanceof ApiError ? err.message : "Failed to load stats")
      })
    return () => {
      cancelled = true
    }
  }, [activeWorkspaceId])

  if (!activeWorkspaceId) {
    return <p className="text-muted-foreground">Join or create a workspace to see the dashboard.</p>
  }

  if (error) {
    return <p className="text-destructive">{error}</p>
  }

  if (!stats) {
    return <p className="text-muted-foreground">Loading dashboard…</p>
  }

  const cards = [
    {
      title: "Total members",
      value: String(stats.total_members),
      hint: "People in this workspace",
      icon: Users,
      tone: "+ ready",
    },
    {
      title: "Admins",
      value: String(stats.admin_count),
      hint: "Can manage users & roles",
      icon: Shield,
      tone: "elevated",
    },
    {
      title: "Members",
      value: String(stats.member_count),
      hint: "Standard access",
      icon: UserRound,
      tone: "stable",
    },
    {
      title: "My workspaces",
      value: String(stats.my_workspaces_count),
      hint: "Across your account",
      icon: Building2,
      tone: "linked",
    },
  ]

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight" data-testid="dashboard-heading">
          Dashboard
        </h1>
        <p className="text-muted-foreground">Overview for {stats.workspace_name}</p>
      </div>

      <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
        {cards.map((card) => (
          <Card key={card.title} data-testid={`stat-card-${card.title.toLowerCase().replace(/\s+/g, "-")}`}>
            <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
              <CardTitle className="text-sm font-medium">{card.title}</CardTitle>
              <card.icon className="size-4 text-muted-foreground" />
            </CardHeader>
            <CardContent>
              <div className="text-2xl font-bold">{card.value}</div>
              <div className="mt-2 flex items-center gap-2">
                <Badge variant="secondary">{card.tone}</Badge>
                <p className="text-xs text-muted-foreground">{card.hint}</p>
              </div>
            </CardContent>
          </Card>
        ))}
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Membership mix</CardTitle>
          <CardDescription>Admin vs member distribution in the active workspace</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="flex h-8 overflow-hidden rounded-md">
            <div
              className="bg-primary transition-all"
              style={{
                width: `${stats.total_members ? (stats.admin_count / stats.total_members) * 100 : 0}%`,
              }}
              title={`Admins: ${stats.admin_count}`}
            />
            <div
              className="bg-chart-2 transition-all"
              style={{
                width: `${stats.total_members ? (stats.member_count / stats.total_members) * 100 : 0}%`,
              }}
              title={`Members: ${stats.member_count}`}
            />
          </div>
          <div className="mt-3 flex gap-4 text-sm text-muted-foreground">
            <span>Admins {stats.admin_count}</span>
            <span>Members {stats.member_count}</span>
          </div>
        </CardContent>
      </Card>

      <Card>
        <CardHeader>
          <CardTitle>Recent members</CardTitle>
          <CardDescription>Latest joins in this workspace</CardDescription>
        </CardHeader>
        <CardContent>
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Name</TableHead>
                <TableHead>Email</TableHead>
                <TableHead>Role</TableHead>
                <TableHead>Joined</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {stats.recent_members.map((m) => (
                <TableRow key={m.id}>
                  <TableCell className="font-medium">{m.full_name}</TableCell>
                  <TableCell>{m.email}</TableCell>
                  <TableCell className="capitalize">{m.role}</TableCell>
                  <TableCell>{new Date(m.joined_at).toLocaleString()}</TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </CardContent>
      </Card>
    </div>
  )
}
