import { Check, Loader2, MessageSquarePlus, Pencil, Send, Square, Trash2, Wrench, X } from "lucide-react"
import { useCallback, useEffect, useRef, useState, type FormEvent, type KeyboardEvent } from "react"
import Markdown from "react-markdown"
import { useNavigate, useParams } from "react-router-dom"

import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { useAuth } from "@/context/AuthContext"
import { api, ApiError, streamChatMessage } from "@/lib/api"
import { cn } from "@/lib/utils"
import type { ChatEngine, ChatMessage, ChatStreamEvent, Conversation } from "@/types"

const ENGINES: Record<ChatEngine, { label: string; path: string; blurb: string }> = {
  openai: { label: "OpenAI SDK", path: "/chat", blurb: "Direct OpenAI SDK tool-calling loop" },
  langgraph: { label: "LangGraph", path: "/langgraph", blurb: "LangChain agent on LangGraph + MCP adapters" },
}

interface ToolRun {
  id: string
  name: string
  arguments: string
  result?: string
}

type Turn =
  | { id: string; role: "user"; content: string }
  | { id: string; role: "assistant"; content: string; tools: ToolRun[]; error?: string; streaming?: boolean }

/** Fold stored rows (assistant tool_calls + tool results) into display turns. */
function toTurns(messages: ChatMessage[]): Turn[] {
  const turns: Turn[] = []
  let current: Extract<Turn, { role: "assistant" }> | null = null
  for (const m of messages) {
    if (m.role === "user") {
      current = null
      turns.push({ id: m.id, role: "user", content: m.content ?? "" })
    } else if (m.role === "assistant") {
      if (!current) {
        current = { id: m.id, role: "assistant", content: "", tools: [] }
        turns.push(current)
      }
      if (m.content) current.content += m.content
      for (const call of m.tool_calls ?? []) {
        current.tools.push({ id: call.id, name: call.function.name, arguments: call.function.arguments })
      }
    } else if (m.role === "tool" && current) {
      const run = current.tools.find((t) => t.id === m.tool_call_id)
      if (run) run.result = m.content ?? ""
    }
  }
  return turns
}

function prettyToolName(name: string) {
  return name.replace("__", " · ").replace(/_/g, " ")
}

function ToolBadge({ run }: { run: ToolRun }) {
  const [open, setOpen] = useState(false)
  return (
    <div className="rounded-md border bg-muted/40 text-xs">
      <button
        type="button"
        className="flex w-full items-center gap-2 px-2 py-1.5 text-left"
        onClick={() => setOpen((o) => !o)}
      >
        {run.result === undefined ? (
          <Loader2 className="size-3 animate-spin" />
        ) : (
          <Wrench className="size-3" />
        )}
        <span className="font-medium">{prettyToolName(run.name)}</span>
        <span className="truncate text-muted-foreground">{run.arguments}</span>
      </button>
      {open && run.result !== undefined ? (
        <pre className="max-h-48 overflow-auto whitespace-pre-wrap border-t px-2 py-1.5 text-muted-foreground">
          {run.result}
        </pre>
      ) : null}
    </div>
  )
}

function AssistantBubble({ turn }: { turn: Extract<Turn, { role: "assistant" }> }) {
  return (
    <div className="flex flex-col items-start gap-2">
      {turn.tools.map((t) => (
        <ToolBadge key={t.id} run={t} />
      ))}
      {turn.content ? (
        <div className="prose-chat max-w-[85%] rounded-2xl bg-muted px-4 py-2 text-sm" data-testid="assistant-reply">
          <Markdown
            components={{
              a: ({ node: _node, ...props }) => (
                <a {...props} target="_blank" rel="noreferrer" className="text-primary underline" />
              ),
              p: ({ node: _node, ...props }) => <p {...props} className="my-1 whitespace-pre-wrap" />,
              ul: ({ node: _node, ...props }) => <ul {...props} className="my-1 list-disc pl-5" />,
              ol: ({ node: _node, ...props }) => <ol {...props} className="my-1 list-decimal pl-5" />,
              code: ({ node: _node, ...props }) => (
                <code {...props} className="rounded bg-background/60 px-1 py-0.5 text-xs" />
              ),
              pre: ({ node: _node, ...props }) => (
                <pre {...props} className="my-2 overflow-auto rounded-md bg-background/60 p-2 text-xs" />
              ),
            }}
          >
            {turn.content}
          </Markdown>
        </div>
      ) : turn.streaming && turn.tools.length === 0 ? (
        <div className="rounded-2xl bg-muted px-4 py-2 text-sm text-muted-foreground">
          <Loader2 className="size-4 animate-spin" />
        </div>
      ) : null}
      {turn.error ? <p className="text-xs text-destructive">{turn.error}</p> : null}
    </div>
  )
}

export function ChatPage({ engine }: { engine: ChatEngine }) {
  const { conversationId } = useParams()
  const navigate = useNavigate()
  const { activeMembership } = useAuth()
  const workspaceId = activeMembership?.workspace_id
  const base = ENGINES[engine].path

  const [conversations, setConversations] = useState<Conversation[]>([])
  const [turns, setTurns] = useState<Turn[]>([])
  const [input, setInput] = useState("")
  const [sending, setSending] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [renamingId, setRenamingId] = useState<string | null>(null)
  const [renameValue, setRenameValue] = useState("")

  const abortRef = useRef<AbortController | null>(null)
  const skipLoadRef = useRef<string | null>(null)
  const bottomRef = useRef<HTMLDivElement | null>(null)

  const refreshList = useCallback(async () => {
    try {
      setConversations(await api.listConversations(engine))
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Failed to load conversations")
    }
  }, [engine])

  // Reload on workspace change; conversations are workspace-scoped.
  useEffect(() => {
    if (!workspaceId) return
    abortRef.current?.abort()
    void refreshList()
  }, [workspaceId, refreshList])

  useEffect(() => {
    if (!workspaceId) return
    if (!conversationId) {
      setTurns([])
      return
    }
    if (skipLoadRef.current === conversationId) {
      skipLoadRef.current = null
      return
    }
    let cancelled = false
    setError(null)
    api
      .getConversation(conversationId)
      .then((c) => {
        if (!cancelled) setTurns(toTurns(c.messages))
      })
      .catch((err) => {
        if (cancelled) return
        setError(err instanceof ApiError ? err.message : "Failed to load conversation")
        if (err instanceof ApiError && err.status === 404) navigate(base, { replace: true })
      })
    return () => {
      cancelled = true
    }
  }, [conversationId, workspaceId, navigate, base])

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: "smooth" })
  }, [turns])

  useEffect(() => () => abortRef.current?.abort(), [])

  function patchAssistant(id: string, fn: (t: Extract<Turn, { role: "assistant" }>) => void) {
    setTurns((prev) =>
      prev.map((t) => {
        if (t.id !== id || t.role !== "assistant") return t
        const copy = { ...t, tools: t.tools.map((r) => ({ ...r })) }
        fn(copy)
        return copy
      }),
    )
  }

  async function send(e?: FormEvent) {
    e?.preventDefault()
    const content = input.trim()
    if (!content || sending) return
    setSending(true)
    setError(null)
    setInput("")

    let convId = conversationId
    try {
      if (!convId) {
        const created = await api.createConversation(engine)
        convId = created.id
        skipLoadRef.current = convId
        navigate(`${base}/${convId}`)
      }
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Failed to start conversation")
      setInput(content)
      setSending(false)
      return
    }

    const assistantId = `pending-${Date.now()}`
    setTurns((prev) => [
      ...prev,
      { id: `user-${Date.now()}`, role: "user", content },
      { id: assistantId, role: "assistant", content: "", tools: [], streaming: true },
    ])

    const controller = new AbortController()
    abortRef.current = controller
    const onEvent = (ev: ChatStreamEvent) => {
      switch (ev.type) {
        case "start":
          setConversations((prev) => prev.map((c) => (c.id === convId ? { ...c, title: ev.title } : c)))
          break
        case "token":
          patchAssistant(assistantId, (t) => {
            t.content += ev.content
          })
          break
        case "tool_call":
          patchAssistant(assistantId, (t) => {
            t.tools.push({ id: ev.id, name: ev.name, arguments: ev.arguments })
          })
          break
        case "tool_result":
          patchAssistant(assistantId, (t) => {
            const run = t.tools.find((r) => r.id === ev.id)
            if (run) run.result = ev.content
          })
          break
        case "error":
          patchAssistant(assistantId, (t) => {
            t.error = ev.message
          })
          break
        case "done":
          break
      }
    }

    try {
      await streamChatMessage(convId, content, onEvent, controller.signal)
    } catch (err) {
      if (!(err instanceof DOMException && err.name === "AbortError")) {
        const message = err instanceof ApiError ? err.message : "Connection lost while streaming"
        patchAssistant(assistantId, (t) => {
          t.error = message
        })
      }
    } finally {
      patchAssistant(assistantId, (t) => {
        t.streaming = false
      })
      abortRef.current = null
      setSending(false)
      void refreshList()
    }
  }

  function onKeyDown(e: KeyboardEvent<HTMLTextAreaElement>) {
    if (e.key === "Enter" && !e.shiftKey) {
      e.preventDefault()
      void send()
    }
  }

  async function onDelete(c: Conversation) {
    if (!window.confirm(`Delete "${c.title}"?`)) return
    try {
      await api.deleteConversation(c.id)
      if (c.id === conversationId) navigate(base)
      await refreshList()
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Failed to delete conversation")
    }
  }

  async function onRename(c: Conversation) {
    const title = renameValue.trim()
    setRenamingId(null)
    if (!title || title === c.title) return
    try {
      await api.renameConversation(c.id, title)
      await refreshList()
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Failed to rename conversation")
    }
  }

  return (
    <div className="flex h-full min-h-0">
      <aside className="flex w-64 shrink-0 flex-col border-r bg-card">
        <div className="space-y-2 p-3">
          <div className="grid grid-cols-2 gap-1 rounded-lg bg-muted p-1" role="tablist" aria-label="Chat engine">
            {(Object.keys(ENGINES) as ChatEngine[]).map((key) => (
              <button
                key={key}
                type="button"
                role="tab"
                aria-selected={key === engine}
                className={cn(
                  "rounded-md px-2 py-1 text-xs font-medium transition-colors",
                  key === engine ? "bg-background shadow-sm" : "text-muted-foreground hover:text-foreground",
                )}
                onClick={() => {
                  if (key === engine) return
                  abortRef.current?.abort()
                  navigate(ENGINES[key].path)
                }}
              >
                {ENGINES[key].label}
              </button>
            ))}
          </div>
          <Button
            className="w-full"
            variant="outline"
            data-testid="new-chat"
            onClick={() => {
              abortRef.current?.abort()
              navigate(base)
            }}
          >
            <MessageSquarePlus className="size-4" />
            New chat
          </Button>
        </div>
        <div className="flex-1 space-y-1 overflow-y-auto px-2 pb-2">
          {conversations.length === 0 ? (
            <p className="px-2 py-4 text-xs text-muted-foreground">No conversations yet.</p>
          ) : null}
          {conversations.map((c) => (
            <div
              key={c.id}
              data-testid="conversation-item"
              data-conversation-title={c.title}
              className={cn(
                "group flex items-center gap-1 rounded-md px-2 py-1.5 text-sm hover:bg-muted",
                c.id === conversationId && "bg-muted font-medium",
              )}
            >
              {renamingId === c.id ? (
                <>
                  <Input
                    autoFocus
                    className="h-7"
                    value={renameValue}
                    onChange={(e) => setRenameValue(e.target.value)}
                    onKeyDown={(e) => {
                      if (e.key === "Enter") void onRename(c)
                      if (e.key === "Escape") setRenamingId(null)
                    }}
                  />
                  <Button size="icon-sm" variant="ghost" onClick={() => void onRename(c)} aria-label="Save title">
                    <Check className="size-3.5" />
                  </Button>
                  <Button size="icon-sm" variant="ghost" onClick={() => setRenamingId(null)} aria-label="Cancel">
                    <X className="size-3.5" />
                  </Button>
                </>
              ) : (
                <>
                  <button
                    type="button"
                    className="min-w-0 flex-1 text-left"
                    onClick={() => navigate(`${base}/${c.id}`)}
                  >
                    <span className="block truncate">{c.title}</span>
                    {c.created_by_name ? (
                      <span className="block truncate text-xs font-normal text-muted-foreground">
                        {c.created_by_name}
                      </span>
                    ) : null}
                  </button>
                  <div className="hidden shrink-0 group-hover:flex">
                    <Button
                      size="icon-sm"
                      variant="ghost"
                      aria-label="Rename"
                      onClick={() => {
                        setRenamingId(c.id)
                        setRenameValue(c.title)
                      }}
                    >
                      <Pencil className="size-3.5" />
                    </Button>
                    <Button size="icon-sm" variant="ghost" aria-label="Delete" onClick={() => void onDelete(c)}>
                      <Trash2 className="size-3.5" />
                    </Button>
                  </div>
                </>
              )}
            </div>
          ))}
        </div>
      </aside>

      <section className="flex min-w-0 flex-1 flex-col">
        <div className="flex-1 overflow-y-auto">
          <div className="mx-auto flex max-w-3xl flex-col gap-4 p-6">
            {turns.length === 0 ? (
              <div className="py-24 text-center text-muted-foreground" data-testid="chat-empty">
                <Badge className="mb-3">{ENGINES[engine].label}</Badge>
                <p className="text-lg font-medium text-foreground">How can I help?</p>
                <p className="mt-1 text-sm">Ask anything. I can search the web and check the time in any timezone.</p>
                <p className="mt-1 text-xs">{ENGINES[engine].blurb}</p>
                <div className="mt-3 flex justify-center gap-2">
                  <Badge variant="secondary">Web search</Badge>
                  <Badge variant="secondary">Time &amp; timezones</Badge>
                </div>
              </div>
            ) : null}
            {turns.map((t) =>
              t.role === "user" ? (
                <div key={t.id} className="flex justify-end">
                  <div className="max-w-[85%] whitespace-pre-wrap rounded-2xl bg-primary px-4 py-2 text-sm text-primary-foreground">
                    {t.content}
                  </div>
                </div>
              ) : (
                <AssistantBubble key={t.id} turn={t} />
              ),
            )}
            <div ref={bottomRef} />
          </div>
        </div>

        <div className="border-t bg-card p-4">
          <div className="mx-auto max-w-3xl">
            {error ? <p className="mb-2 text-sm text-destructive">{error}</p> : null}
            <form className="flex items-end gap-2" onSubmit={send}>
              <textarea
                className="max-h-40 min-h-10 flex-1 resize-none rounded-lg border bg-background px-3 py-2 text-sm outline-none focus-visible:ring-2 focus-visible:ring-ring/50"
                data-testid="chat-composer"
                placeholder="Message… (Enter to send, Shift+Enter for newline)"
                rows={1}
                value={input}
                onChange={(e) => setInput(e.target.value)}
                onKeyDown={onKeyDown}
                disabled={sending}
              />
              {sending ? (
                <Button type="button" variant="outline" size="icon-lg" onClick={() => abortRef.current?.abort()} aria-label="Stop">
                  <Square className="size-4" />
                </Button>
              ) : (
                <Button
                  type="submit"
                  size="icon-lg"
                  disabled={!input.trim()}
                  aria-label="Send"
                  data-testid="chat-send"
                >
                  <Send className="size-4" />
                </Button>
              )}
            </form>
          </div>
        </div>
      </section>
    </div>
  )
}
