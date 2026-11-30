# GenAI Frameworks Guide

A practical reference covering the core GenAI topics: **Models**, **Prompt Engineering**, **Embeddings**, **Semantic Search**, **Vector Databases**, **RAG**, **Tool Usage / Function Calling**, **MCP (Model Context Protocol)**, and the **OpenAI** and **LangChain** ecosystems (LangChain, LangGraph, LangSmith).

Running example used throughout: the **Constitution of India** (about 500 pages) and the question **"Explain Article 370 of the Constitution of India."**

> Code examples target the package versions pinned in `backend/requirements.txt` of this project: `openai`, `langchain==1.5.2`, `langgraph==1.2.24`, `langchain-openai==1.8.5`, `langchain-mcp-adapters==0.3.2`, and `mcp==1.30.0`. Replace `MODEL` with any chat model your account has access to.

---

## Table of Contents

1. [The Big Picture](#1-the-big-picture)
2. [Models (LLMs)](#2-models-llms)
3. [Prompt Engineering](#3-prompt-engineering)
4. [Embeddings](#4-embeddings)
5. [Semantic Search](#5-semantic-search)
6. [Vector Databases](#6-vector-databases)
7. [RAG (Retrieval-Augmented Generation)](#7-rag-retrieval-augmented-generation)
8. [Tool Usage and Function Calling](#8-tool-usage-and-function-calling)
9. [MCP (Model Context Protocol) and MCP Servers](#9-mcp-model-context-protocol-and-mcp-servers)
10. [The OpenAI Ecosystem](#10-the-openai-ecosystem)
11. [The LangChain Ecosystem](#11-the-langchain-ecosystem)
12. [LangGraph](#12-langgraph)
13. [LangSmith](#13-langsmith)
14. [How Everything Fits Together](#14-how-everything-fits-together)
15. [Glossary](#15-glossary)

---

## 1. The Big Picture

A Large Language Model (LLM) is very good at language, but on its own it:

- Only knows what was in its training data, up to a cutoff date.
- Does not know your private documents (for example, your company's policies or a PDF you uploaded).
- Cannot take actions (send an email, query a database, read a file) unless you give it tools.
- Can produce confident but wrong answers (hallucinations) when it lacks information.

Every topic in this guide addresses one of those limitations:

| Limitation | Solution | Topic |
|---|---|---|
| Model is a black box that needs instructions | Write clear instructions and examples | Prompt Engineering |
| Model does not know your documents | Retrieve relevant text and put it in the prompt | RAG |
| Computers cannot compare meaning directly | Convert text into vectors | Embeddings |
| Keyword search misses meaning | Search by vector similarity | Semantic Search |
| Vectors must be stored and searched fast | Store them in a vector database | Vector DB |
| Model must take actions | Let it call functions/tools | Tool Usage |
| Every app builds its own tool integrations | Standardize tool/context access | MCP |
| Building multi-step apps is messy | Use frameworks | LangChain, LangGraph |
| Apps are hard to debug and evaluate | Trace and evaluate runs | LangSmith |

---

## 2. Models (LLMs)

### What it is

A **model** is a neural network trained to predict the next token (a word piece) in a sequence. Because it learned from huge amounts of text, it can summarize, translate, reason, write code, and answer questions. In an application, you send it a list of messages and it returns a message.

Key concepts:

- **Token**: a chunk of text (roughly ¾ of an English word). Pricing and context limits are measured in tokens.
- **Context window**: the maximum number of tokens the model can read in one request (input plus output).
- **Temperature**: controls randomness. Low values give more deterministic output; higher values give more varied output.
- **Chat roles**: `system` (instructions and persona), `user` (human input), `assistant` (model output), and `tool` (results returned from tool calls).
- **Multimodal models**: accept images, audio, or files in addition to text.
- **Reasoning models**: spend extra tokens "thinking" before answering. Better at multi-step problems, slower and more expensive.

### OpenAI API for models

OpenAI offers two main text-generation endpoints:

| API | Endpoint | Status | Use it for |
|---|---|---|---|
| **Responses API** | `POST /v1/responses` | Recommended for new projects | Text generation, function calling, built-in tools, MCP tools, multi-turn state |
| **Chat Completions API** | `POST /v1/chat/completions` | Still supported, widely used in existing code | Simple chat and tool calling in older codebases |

A minimal Responses API call:

```python
from openai import OpenAI

client = OpenAI()  # reads OPENAI_API_KEY from the environment
MODEL = "gpt-5.5"  # replace with a model your account supports

response = client.responses.create(
    model=MODEL,
    input="Explain what a context window is in two sentences.",
)

print(response.output_text)   # convenience property with the final text
print(response.usage)         # input_tokens, output_tokens, total_tokens
```

### LangChain abstraction for models

LangChain wraps every provider behind a common interface, so you can swap OpenAI, Anthropic, Google, or a local model (such as Ollama) with a one-line change.

```python
from langchain_openai import ChatOpenAI

llm = ChatOpenAI(model="gpt-5.5", temperature=0)
reply = llm.invoke("Explain what a context window is in two sentences.")
print(reply.content)
```

LangChain's `create_agent` (section 8) also accepts model strings such as `"openai:gpt-5.5"`, `"anthropic:claude-sonnet-5"`, or `"ollama:<model-name>"`.

---

## 3. Prompt Engineering

### What it is

**Prompt engineering** is the practice of writing the instructions and context you send to a model so that it produces the output you want. Because the model only sees text, the prompt is the program.

### Core techniques

| Technique | What it is | Example |
|---|---|---|
| **System prompt** | Sets role, rules, tone, and output format | "You are a constitutional law tutor. Answer only from the provided context." |
| **Zero-shot** | Ask directly, no examples | "Summarize Article 370." |
| **Few-shot** | Provide examples of input and desired output | Two example Q&A pairs, then the new question |
| **Chain-of-thought** | Ask the model to reason step by step | "Think through the steps, then answer." (Reasoning models do this internally.) |
| **Role and audience** | Specify who the answer is for | "Explain to a first-year law student." |
| **Constraints** | Length, format, and what not to do | "Use at most 5 bullet points. Say 'I don't know' if the context lacks the answer." |
| **Structured output** | Ask for JSON or a schema | "Return `{ "article": ..., "summary": ..., "pages": [...] }`." |
| **Grounding** | Give the model source text and require answers from it | Used heavily in RAG (section 7) |

### Example: a grounded prompt

```text
SYSTEM:
You are a helpful assistant for the Constitution of India.
Answer ONLY from the context provided. If the context does not contain the answer,
say "The provided context does not cover this." Cite the page number for each claim.

USER:
Context:
[page 412] ... Article 370 provided special status to the State of Jammu and Kashmir ...
[page 413] ... clause (3) empowered the President to declare the Article inoperative ...

Question: Explain Article 370 in 5 bullet points.
```

### Prompt templates in LangChain

Templates separate fixed instructions from variable input, so the same prompt can be reused safely.

```python
from langchain_core.prompts import ChatPromptTemplate

prompt = ChatPromptTemplate.from_messages([
    ("system", "You are a constitutional law tutor. Answer only from the context."),
    ("human", "Context:\n{context}\n\nQuestion: {question}"),
])

messages = prompt.invoke({
    "context": "[page 412] Article 370 provided special status ...",
    "question": "What did Article 370 do?",
})
```

### Prompt engineering checklist

- State the task, the audience, and the output format explicitly.
- Give the model permission to say "I don't know" to reduce hallucinations.
- Put the most important instructions at the start or end of long prompts.
- Use delimiters (`"""`, XML-like tags, or headings) to separate instructions from data.
- Test prompts against a fixed set of questions (see LangSmith, section 13) instead of judging by one answer.

---

## 4. Embeddings

### What it is

An **embedding** is a list of numbers (a vector) that represents the meaning of a piece of text. Texts with similar meaning produce vectors that point in similar directions.

```text
"Article 370 gave special status to Jammu and Kashmir"  -> [0.021, -0.113, 0.407, ... 1536 numbers]
"Special autonomy for the state of J&K"                 -> [0.019, -0.109, 0.398, ... 1536 numbers]
"How to bake sourdough bread"                          -> [-0.260, 0.044, -0.031, ... 1536 numbers]
```

The first two vectors are close to each other, even though they share few words. The third is far away. This is what makes **semantic search** possible.

Embeddings are produced by a separate **embedding model**. They are not generated text. Language models produce text; embedding models produce vectors.

### OpenAI embedding models

| Model | Default dimensions | Notes |
|---|---|---|
| `text-embedding-3-small` | 1536 | Cheaper and faster. Good default for most RAG use cases. |
| `text-embedding-3-large` | 3072 | More accurate, more storage. Can be shortened with `dimensions`. |
| `text-embedding-ada-002` | 1536 | Older generation. Kept for compatibility. |

The `dimensions` parameter (supported in `text-embedding-3` and later) shortens a vector while keeping most of its meaning. For example, `text-embedding-3-large` with `dimensions=1024` fits a vector store that only accepts 1024-dimension vectors.

### Embeddings API example

```python
from openai import OpenAI

client = OpenAI()

response = client.embeddings.create(
    model="text-embedding-3-small",
    input="Article 370 provided special status to Jammu and Kashmir.",
)

vector = response.data[0].embedding
print(len(vector))           # 1536
print(response.usage)        # prompt_tokens, total_tokens
```

Limits to remember (from the OpenAI Embeddings reference):

- Each input can be at most **8192 tokens**.
- A single request can contain up to **2048** inputs in an array.
- A single request can total at most **300,000 tokens** across all inputs.
- `encoding_format` can be `float` (default) or `base64`.

### Embeddings in LangChain

```python
from langchain_openai import OpenAIEmbeddings

embeddings = OpenAIEmbeddings(model="text-embedding-3-small")

vector = embeddings.embed_query("What is Article 370?")          # one query
vectors = embeddings.embed_documents(["chunk one", "chunk two"]) # many chunks
```

Use `embed_documents` for the chunks you store and `embed_query` for the user's question. Both must use the same embedding model, or the distances between vectors are meaningless.

### Similarity measures

| Measure | Meaning | Typical use |
|---|---|---|
| **Cosine similarity** | Angle between vectors, from -1 to 1 (higher = more similar) | Most text search. OpenAI embeddings are designed for it. |
| **Dot product** | Cosine similarity scaled by vector length | Used when vectors are normalized (same result as cosine) |
| **Euclidean (L2) distance** | Straight-line distance (lower = more similar) | Image and some custom embeddings |

```python
import numpy as np

def cosine_similarity(a, b):
    a, b = np.array(a), np.array(b)
    return float(a @ b / (np.linalg.norm(a) * np.linalg.norm(b)))
```

---

## 5. Semantic Search

### What it is

**Semantic search** finds content by meaning rather than exact keywords. The query is embedded, and the system returns the stored chunks whose vectors are closest to the query vector.

| Keyword search | Semantic search |
|---|---|
| Matches words ("370") | Matches meaning ("special status of J&K") |
| Fails on synonyms | Handles paraphrases |
| Fast and cheap, no model needed | Needs an embedding model and a vector index |
| Good for IDs, codes, exact phrases | Good for questions and concepts |

Example: the query "Why did India give Kashmir autonomy?" has almost no keyword overlap with the Article 370 text, but semantic search still ranks the right passage highly.

### How it works, step by step

1. Split the documents into chunks (section 7).
2. Embed each chunk and store the vector with its text and metadata.
3. For each query, embed the query with the same model.
4. Find the `k` stored vectors most similar to the query vector (top-k).
5. Return those chunks with their scores.

### Exact vs approximate search

- **Exact (brute force)**: compare the query with every vector. Accurate, but slow for millions of vectors.
- **Approximate Nearest Neighbor (ANN)**: indexes such as HNSW or IVF trade a tiny amount of accuracy for large speed gains. Vector databases use ANN by default.

### Hybrid search

Many production systems combine semantic search with keyword search (BM25) and merge the results. This helps when the query contains exact terms such as an article number ("Article 370") alongside a concept.

### Metadata filters

Store metadata (source document, page, chapter, date) with each vector so you can narrow results, for example: "search only chunks where `part = "XXI"`."

---

## 6. Vector Databases

### What it is

A **vector database** stores embeddings together with their original text and metadata, and supports fast similarity search over them using ANN indexes. You can store vectors in a plain list for small experiments, but a vector database handles persistence, filtering, scaling, and updates.

### Common options

| Database | Type | Strengths | Typical use |
|---|---|---|---|
| **ChromaDB** | Open source, embedded or server | Very easy to start, runs locally, Python-first | Prototypes, local RAG, learning |
| **Pinecone** | Fully managed cloud | No infrastructure to run, scales automatically | Production SaaS apps that want zero ops |
| **Weaviate** | Open source, self-hosted or cloud | Built-in hybrid search, modules, GraphQL and REST APIs | Hybrid search and rich schemas |
| **Qdrant** | Open source (Rust), self-hosted or cloud | Fast filtering, payload indexes, good performance per cost | Filter-heavy workloads |
| **Milvus** | Open source, distributed | Designed for very large datasets (billions of vectors) | Large-scale enterprise search |
| **pgvector** | PostgreSQL extension | Keeps vectors next to relational data | Teams already on Postgres |

For learning and this Constitution example, **ChromaDB** or **an in-memory store** is enough. For production, choose based on scale, hosting preference, and filter requirements.

### Initialize a vector store in LangChain

```python
from langchain_chroma import Chroma
from langchain_openai import OpenAIEmbeddings

embeddings = OpenAIEmbeddings(model="text-embedding-3-small")

vector_store = Chroma(
    collection_name="constitution_of_india",
    embedding_function=embeddings,
    persist_directory="./chroma_db",   # saved to disk; remove for in-memory only
)
```

For quick experiments without any server:

```python
from langchain_core.vectorstores import InMemoryVectorStore

vector_store = InMemoryVectorStore(embeddings)  # lost when the process exits
```

### Core operations

```python
# Insert (embeds the text for you and stores it)
ids = vector_store.add_documents(documents=chunks)

# Search by text query
results = vector_store.similarity_search("What is Article 370?", k=4)
for doc in results:
    print(doc.metadata.get("page"), doc.page_content[:100])

# Search with a score
scored = vector_store.similarity_search_with_score("What is Article 370?", k=4)
```

`add_documents` and `similarity_search` take care of embedding internally, using the `embeddings` object you passed when you created the store.

---

## 7. RAG (Retrieval-Augmented Generation)

### What it is

**RAG** means: **retrieve** relevant information from your own data, **augment** the prompt with it, then **generate** an answer with a language model.

The model does not need to memorize your documents. It reads the relevant parts at question time, which means:

- Answers can cite sources (page numbers, article numbers).
- Documents can be updated without retraining the model.
- Hallucinations drop because the model is grounded in retrieved text.
- Access control is easier: you only retrieve what the user is allowed to see.

### RAG pipeline

```mermaid
flowchart LR
    subgraph Ingestion [Offline: ingestion]
        A[Documents / PDFs] --> B[Load pages]
        B --> C[Split into chunks]
        C --> D[Embedding model]
        D --> E[(Vector DB)]
    end
    subgraph Query [Online: each question]
        Q[User question] --> F[Embed question]
        F --> G[Similarity search]
        E --> G
        G --> H[Top-k chunks]
        H --> I[Prompt: context + question]
        I --> J[LLM]
        J --> K[Answer with citations]
    end
```

### The five stages

| Stage | Purpose | Key decisions |
|---|---|---|
| **1. Load** | Read the source files | PDF, HTML, Word, database, API. Keep metadata such as page and source. |
| **2. Split (chunk)** | Break text into pieces the embedding model and LLM can handle | Chunk size, overlap, splitter type |
| **3. Embed and index** | Convert chunks to vectors and store them | Embedding model, vector DB, metadata |
| **4. Retrieve** | Find the most relevant chunks for a question | `k`, similarity threshold, filters, reranking |
| **5. Generate** | Ask the LLM to answer from the retrieved context | Prompt wording, citation format, refusal rule |

### Chunking: the most important decision

The Constitution of India is about 500 pages. You cannot send it to the model in one request, and you do not want to. You split it into **chunks**, embed each one, and retrieve only the relevant ones.

Chunking options:

| Strategy | How it works | Pros | Cons |
|---|---|---|---|
| **One page = one chunk** | Each PDF page becomes one chunk | Simple, keeps exact page citations | Pages vary in length; a dense page may be too large; an article can span pages |
| **Fixed size with overlap** | Every N characters or tokens, with M characters repeated from the previous chunk | Predictable sizes | Can cut sentences or articles in half |
| **Recursive character splitting** | Splits on paragraphs, then sentences, then words, to stay under a max size | Respects natural boundaries | Needs tuning |
| **Semantic / structural** | Splits on headings (Part, Article, Clause) | Best meaning boundaries | Requires document-specific parsing |

Practical advice for this use case:

- Start with **recursive splitting** (about 1000 characters per chunk, 200 overlap), and keep the **page number as metadata**. Page-level citation is still possible.
- If you do use one page per chunk, check that no page is too long for the embedding model and that articles that span pages are still retrievable. Overlap or merging adjacent pages helps.
- Store structural metadata such as `article`, `part`, and `page` when you can parse it. Filters on `article` are more accurate than semantic search for "Article 370" questions.

### Full RAG example with LangChain

```python
from langchain_community.document_loaders import PyPDFLoader
from langchain_text_splitters import RecursiveCharacterTextSplitter
from langchain_core.vectorstores import InMemoryVectorStore
from langchain_openai import ChatOpenAI, OpenAIEmbeddings

# 1. Load: one Document per page, with metadata["page"]
loader = PyPDFLoader("constitution_of_india.pdf")
docs = loader.load()

# 2. Split into chunks, keeping start offsets
splitter = RecursiveCharacterTextSplitter(
    chunk_size=1000,
    chunk_overlap=200,
    add_start_index=True,
)
chunks = splitter.split_documents(docs)

# 3. Embed and index
embeddings = OpenAIEmbeddings(model="text-embedding-3-small")
vector_store = InMemoryVectorStore(embeddings)   # use Chroma for persistence
vector_store.add_documents(documents=chunks)

# 4 and 5. Retrieve and generate
llm = ChatOpenAI(model="gpt-5.5", temperature=0)

def answer(question: str, k: int = 4) -> str:
    hits = vector_store.similarity_search(question, k=k)
    context = "\n\n".join(
        f"[page {d.metadata.get('page')}] {d.page_content}" for d in hits
    )
    messages = [
        ("system",
         "Answer only from the context. Cite page numbers in square brackets. "
         "If the context does not contain the answer, say so."),
        ("user", f"Context:\n{context}\n\nQuestion: {question}"),
    ]
    return llm.invoke(messages).content

print(answer("Explain Article 370 of the Constitution of India."))
```

### RAG with an LCEL chain

LangChain Expression Language (LCEL) composes steps with the `|` operator. The same RAG flow can be written as a reusable chain:

```python
from langchain_core.output_parsers import StrOutputParser
from langchain_core.prompts import ChatPromptTemplate
from langchain_core.runnables import RunnablePassthrough

retriever = vector_store.as_retriever(search_kwargs={"k": 4})

prompt = ChatPromptTemplate.from_messages([
    ("system", "Answer only from the context. Cite page numbers."),
    ("human", "Context:\n{context}\n\nQuestion: {question}"),
])

def format_docs(docs):
    return "\n\n".join(f"[page {d.metadata.get('page')}] {d.page_content}" for d in docs)

rag_chain = (
    {"context": retriever | format_docs, "question": RunnablePassthrough()}
    | prompt
    | llm
    | StrOutputParser()
)

print(rag_chain.invoke("Explain Article 370 of the Constitution of India."))
```

### Common RAG failure modes

| Symptom | Likely cause | Fix |
|---|---|---|
| Answer is generic or wrong | Wrong chunks retrieved | Tune chunking, increase `k`, add metadata filters, add reranking |
| Answer is cut off mid-article | Chunks too small or no overlap | Increase overlap or chunk size; merge neighboring chunks |
| Model ignores the context | Weak prompt | Require grounding, put context before question, lower temperature |
| Wrong article from a similar one | Semantic search confuses near neighbors | Hybrid search (keyword plus vector) or article-level filters |
| Good answer, no citation | Metadata not passed into context | Include page and source in each context block |

### Advanced RAG patterns

- **Query rewriting**: the LLM rewrites a vague question into a better search query.
- **Multi-query retrieval**: generate several phrasings and merge the results.
- **Reranking**: retrieve 20 chunks by vector search, then use a cross-encoder reranker to keep the best 4.
- **Parent-child chunks**: search small chunks for precision, but send the larger parent section to the LLM for context.
- **Agentic RAG**: let an agent decide when and what to search, possibly across several sources (see sections 8 and 12).

---

## 8. Tool Usage and Function Calling

### What it is

**Tool usage** (also called **function calling**) lets a model request that your code run a function. The model does not execute the function itself. Instead it returns a structured request such as `get_weather(city="Tokyo")`, your code runs it, and you return the result so the model can continue.

```text
1. You send: user message + list of tool definitions (name, description, JSON schema)
2. Model returns: function_call(name="search_constitution", arguments={"query": "Article 370"})
3. Your code runs the function and gets a result
4. You send back: function_call_output(result)
5. Model returns: final answer using the result
```

Tools are how an LLM stops being only a text generator and starts acting: querying databases, calling APIs, reading files, or running RAG as a tool.

### OpenAI Responses API tool loop

```python
import json
from openai import OpenAI

client = OpenAI()
MODEL = "gpt-5.5"

def get_weather(city: str) -> dict:
    return {"city": city, "temperature_c": 18}  # replace with a real API call

tools = [{
    "type": "function",
    "name": "get_weather",
    "description": "Get the current weather for a city.",
    "strict": True,
    "parameters": {
        "type": "object",
        "properties": {"city": {"type": "string"}},
        "required": ["city"],
        "additionalProperties": False,
    },
}]

input_list = [{"role": "user", "content": "What is the weather in Paris?"}]

# First call: the model decides whether to call a tool
response = client.responses.create(model=MODEL, tools=tools, input=input_list)
input_list += response.output  # keep the function_call items in the history

# Run every requested function and return the outputs
for item in response.output:
    if item.type == "function_call" and item.name == "get_weather":
        args = json.loads(item.arguments)
        result = get_weather(**args)
        input_list.append({
            "type": "function_call_output",
            "call_id": item.call_id,
            "output": json.dumps(result),
        })

# Second call: the model writes the final answer
final = client.responses.create(model=MODEL, tools=tools, input=input_list)
print(final.output_text)
```

Notes from the OpenAI function-calling guide:

- `strict: True` with `additionalProperties: False` makes the model's arguments follow your schema exactly.
- A tool's `description` matters. The model chooses tools based on it, so write it the way you would explain the tool to a colleague.
- The model can request several tool calls in one response (parallel tool calls). Run them all and return all outputs.
- OpenAI also supports asynchronous tool calls (`async` tools that run in the background while the model keeps working) and programmatic tool calling for multi-step workflows. Check the current docs for availability on your model.

### LangChain tools and agents

In LangChain, a tool is a Python function with a docstring, decorated with `@tool`. The docstring and type hints become the schema the model sees.

```python
from langchain.agents import create_agent
from langchain.tools import tool

@tool
def search_constitution(query: str) -> str:
    """Search the Constitution of India and return relevant passages with page numbers."""
    hits = vector_store.similarity_search(query, k=3)
    return "\n\n".join(f"[page {d.metadata.get('page')}] {d.page_content}" for d in hits)

@tool
def get_weather(city: str) -> str:
    """Get the current weather for a city."""
    return f"22°C and clear in {city}"  # replace with a real API call

agent = create_agent(
    model="openai:gpt-5.5",
    tools=[search_constitution, get_weather],
    system_prompt="Use tools when you need facts. Cite page numbers for constitutional answers.",
)

result = agent.invoke({
    "messages": [{"role": "user", "content": "Explain Article 370 and cite the pages."}]
})
print(result["messages"][-1].content)
```

`create_agent` runs the loop for you: the model decides, the tool runs, the result goes back to the model, and this repeats until the model answers without a tool call. This is the **ReAct** pattern (Reason + Act).

### Tool design guidelines

- One tool, one clear job. Prefer `search_constitution` over a generic `do_anything`.
- Keep arguments simple and typed. Use enums for fixed choices.
- Return concise, structured text. Huge outputs waste context and money.
- Make errors readable ("Article 999 does not exist") so the model can recover.
- Restrict dangerous tools (delete, send, pay) and require confirmation (human-in-the-loop, covered in section 12).

---

## 9. MCP (Model Context Protocol) and MCP Servers

### What it is

The **Model Context Protocol (MCP)** is an open standard that connects AI applications to external context and capabilities. It defines one common way for an AI app to discover and use:

- **Tools**: functions the model can call (for example, `search_constitution`, `create_github_issue`).
- **Resources**: data the app can read and attach as context (for example, a file or a database row).
- **Prompts**: reusable prompt templates the user can invoke (for example, a slash command).

Before MCP, every AI app needed its own custom integration for each data source or tool. With MCP, you write one **MCP server** per capability, and any MCP-compatible app (a chat app, an IDE, an agent framework) can use it.

An **MCP server** is a small program that exposes tools, resources, and prompts over the protocol. Examples: a server that wraps your RAG index, a server for GitHub, a server for a database, or a server for your file system.

### Architecture

```mermaid
flowchart LR
    subgraph Host [Host application: chat app, IDE, or agent]
        LLM[LLM]
        C1[MCP Client 1]
        C2[MCP Client 2]
    end
    C1 <-->|JSON-RPC over stdio or HTTP| S1[MCP Server: Constitution RAG]
    C2 <-->|JSON-RPC over stdio or HTTP| S2[MCP Server: GitHub or database]
    LLM --- C1
    LLM --- C2
```

| Role | Responsibility |
|---|---|
| **Host** | The application the user interacts with. It creates clients, enforces user consent and security policies, and coordinates the LLM. |
| **Client** | A connector inside the host. Each client has a one-to-one session with one server. |
| **Server** | Exposes tools, resources, and prompts. It can run locally (a child process over stdio) or remotely (over HTTP). |

Messages are **JSON-RPC 2.0**. The protocol starts with a capability negotiation handshake so the client knows what the server supports.

### MCP primitives

| Primitive | Who controls it | Description | Example |
|---|---|---|---|
| **Prompts** | User | Templates invoked by user choice | Slash command "/explain-article" |
| **Resources** | Application | Context the app attaches | A PDF page, a file, a git history |
| **Tools** | Model | Functions the LLM can call | `search_constitution(query)` |

### Build a simple MCP server (Python)

Using the official Python SDK (`mcp`, pinned at 1.30.0 in this project), the `FastMCP` helper turns decorated functions into MCP tools:

```python
# constitution_mcp_server.py
from mcp.server.fastmcp import FastMCP

mcp = FastMCP("constitution-of-india")

@mcp.tool()
def search_constitution(query: str) -> str:
    """Search the Constitution of India and return relevant passages with page numbers."""
    hits = vector_store.similarity_search(query, k=3)   # reuse the RAG index from section 7
    return "\n\n".join(f"[page {d.metadata.get('page')}] {d.page_content}" for d in hits)

@mcp.resource("constitution://article/{number}")
def get_article(number: str) -> str:
    """Return the text of an article by number."""
    hits = vector_store.similarity_search(f"Article {number}", k=1)
    return hits[0].page_content if hits else "Not found"

if __name__ == "__main__":
    # stdio: the host starts this process and talks over stdin/stdout.
    mcp.run(transport="stdio")
```

Important: with stdio transport, **do not print to stdout** from the server, because stdout carries protocol messages. Write logs to stderr or use the `logging` module.

Note: the MCP Python SDK is moving to a v2 line where `FastMCP` is renamed to `MCPServer` with the same decorator style. The 1.x line (this project's pin) uses `FastMCP`.

### Using MCP servers from LangChain

The `langchain-mcp-adapters` package (pinned in this project) converts tools exposed by MCP servers into LangChain tools, so a LangChain agent can use them directly. Check its docs for the exact client setup in your version, since its API evolves.

### MCP vs. function calling vs. RAG

| Concept | What it is | Where it lives |
|---|---|---|
| **Function calling** | The model's ability to request a function call | Inside the model API (OpenAI, Anthropic, and others) |
| **MCP** | A protocol for exposing tools, resources, and prompts to any AI app | Between the app and external servers |
| **RAG** | A pattern: retrieve documents, then generate | An application design, often exposed as a tool or as a fixed step |

They are complementary. Your app can expose a RAG search as an MCP tool, and the model calls it through function calling, with the MCP client carrying the request to your server.

---

## 10. The OpenAI Ecosystem

OpenAI provides the models and the core APIs most GenAI applications build on.

| Capability | API | Purpose |
|---|---|---|
| Text generation | Responses API (`client.responses.create`) | Chat, reasoning, structured output, tool calls |
| Legacy chat | Chat Completions API (`client.chat.completions.create`) | Older chat interface, still supported |
| Embeddings | Embeddings API (`client.embeddings.create`) | Vectors for semantic search and RAG |
| Function calling | Tools parameter on Responses or Chat Completions | Let the model call your functions |
| Built-in tools | Tools parameter with hosted tool types | Web search, file search, and similar hosted capabilities |
| MCP tools | Tools parameter pointing at a remote MCP server | Use MCP servers directly from the Responses API |
| Async tool calls | Tool definitions with `async` | Run long tool calls in the background while the model continues |

### Embeddings in the OpenAI ecosystem

- `text-embedding-3-small` (1536 dims) and `text-embedding-3-large` (3072 dims) are the current recommended embedding models.
- The same model must be used for indexing and querying.
- Batch many chunks per request for efficiency (up to 2048 inputs, 300k total tokens).

### How the OpenAI pieces combine for this topic

```text
Documents --(Embeddings API)--> vectors --> vector DB
Question  --(Embeddings API)--> query vector --> similarity search --> chunks
chunks + question --(Responses API)--> grounded answer
```

### Minimal end-to-end RAG using only the OpenAI SDK

```python
from openai import OpenAI
import numpy as np

client = OpenAI()
EMBED_MODEL = "text-embedding-3-small"
CHAT_MODEL = "gpt-5.5"

chunks = [
    "[page 412] Article 370 provided special status to the State of Jammu and Kashmir.",
    "[page 413] Clause (3) empowered the President to declare the Article inoperative.",
    "[page 88] Article 21 protects life and personal liberty.",
]

def embed(texts):
    resp = client.embeddings.create(model=EMBED_MODEL, input=texts)
    return np.array([d.embedding for d in resp.data])

chunk_vectors = embed(chunks)

def ask(question: str, top_k: int = 2) -> str:
    q = embed([question])[0]
    scores = chunk_vectors @ q / (np.linalg.norm(chunk_vectors, axis=1) * np.linalg.norm(q))
    best = [chunks[i] for i in np.argsort(scores)[::-1][:top_k]]
    response = client.responses.create(
        model=CHAT_MODEL,
        instructions="Answer only from the context and cite page numbers.",
        input=f"Context:\n" + "\n".join(best) + f"\n\nQuestion: {question}",
    )
    return response.output_text

print(ask("Explain Article 370."))
```

This is the same RAG idea as section 7, without a framework, so you can see every step.

---

## 11. The LangChain Ecosystem

**LangChain** is an open-source framework for building LLM applications. It gives you consistent building blocks (models, prompts, embeddings, vector stores, retrievers, tools, agents) that work across providers.

### Package layout

| Package | What it provides |
|---|---|
| `langchain-core` | Base abstractions: messages, prompts, runnables, tools, vector store interface, documents |
| `langchain` | High-level API including `create_agent` and middleware |
| `langchain-openai` | OpenAI integrations: `ChatOpenAI`, `OpenAIEmbeddings` |
| `langchain-text-splitters` | `RecursiveCharacterTextSplitter` and other splitters |
| `langchain-community` | Document loaders (PDF, web, Notion, and more) and many third-party integrations |
| `langchain-chroma` | Chroma vector store integration |
| `langchain-mcp-adapters` | Use MCP server tools inside LangChain |
| `langgraph` | Stateful graph orchestration (section 12) |
| `langsmith` | Tracing and evaluation (section 13) |

### Core building blocks

| Building block | Purpose | Example class or function |
|---|---|---|
| Chat model | Calls an LLM | `ChatOpenAI`, `init_chat_model("openai:gpt-5.5")` |
| Prompt template | Reusable prompts with variables | `ChatPromptTemplate` |
| Output parser | Converts model output to a Python value | `StrOutputParser`, Pydantic output |
| Embeddings | Text to vectors | `OpenAIEmbeddings` |
| Document loader | Reads files into `Document` objects | `PyPDFLoader` |
| Text splitter | Chunks documents | `RecursiveCharacterTextSplitter` |
| Vector store | Stores and searches vectors | `Chroma`, `InMemoryVectorStore` |
| Retriever | Wraps a vector store as a search interface | `vector_store.as_retriever()` |
| Tool | Function the model can call | `@tool` |
| Agent | Model plus tools in a loop | `create_agent` |

### LCEL: composing with the pipe operator

Every component implements the same `Runnable` interface (`invoke`, `stream`, `batch`). You chain them with `|`:

```python
from langchain_core.output_parsers import StrOutputParser
from langchain_core.prompts import ChatPromptTemplate
from langchain_openai import ChatOpenAI

prompt = ChatPromptTemplate.from_messages([
    ("system", "You are a concise constitutional law tutor."),
    ("human", "Explain {topic} in three bullet points."),
])

chain = prompt | ChatOpenAI(model="gpt-5.5") | StrOutputParser()

print(chain.invoke({"topic": "Article 370"}))
```

The same `chain` can be streamed with `chain.stream(...)` or run on many inputs with `chain.batch([...])`.

### When to use what

| Need | Use |
|---|---|
| A single model call with a template | LangChain prompt plus model (LCEL chain) |
| A fixed pipeline such as ingest, retrieve, answer | RAG chain (LCEL) |
| The model chooses which tools to call | `create_agent` |
| Complex branching, loops, persistence, human approval | LangGraph |
| Seeing what happened inside a run, evaluating quality | LangSmith |

---

## 12. LangGraph

### What it is

**LangGraph** is a low-level framework for building **stateful, multi-step agents and workflows** as graphs. Each node is a step (a Python function), each edge is a transition, and a shared **state** object flows through the graph.

LangGraph is useful when a plain chain or `create_agent` is not enough, for example when you need:

- Explicit control over the order of steps and conditional branches.
- Loops (retry until the answer is grounded).
- Persistence: resume a conversation or a run after a crash, or across days.
- Human-in-the-loop: pause for approval before sending an email or running a payment.
- Parallel branches and multi-agent coordination.

### Core concepts

| Concept | Meaning |
|---|---|
| **State** | A `TypedDict` describing the data that flows through the graph |
| **Node** | A function that reads the state and returns updates to it |
| **Edge** | A fixed transition from one node to another |
| **Conditional edge** | A function that picks the next node based on the state |
| **Reducer** | How updates merge into the state (for example, appending to a list) |
| **Checkpointer** | Saves state after each step so a run can be resumed (in memory, SQLite, or Postgres) |
| **Thread** | A conversation identified by `thread_id`, with its own saved state |
| **Interrupt** | Pauses the graph so a human can review, then resumes it |

### Example: a RAG workflow as a graph

```python
from typing import TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import END, START, StateGraph

class RAGState(TypedDict):
    question: str
    context: str
    answer: str

def retrieve(state: RAGState) -> dict:
    hits = vector_store.similarity_search(state["question"], k=4)
    context = "\n\n".join(f"[page {d.metadata.get('page')}] {d.page_content}" for d in hits)
    return {"context": context}

def generate(state: RAGState) -> dict:
    reply = llm.invoke([
        ("system", "Answer only from the context. Cite page numbers."),
        ("user", f"Context:\n{state['context']}\n\nQuestion: {state['question']}"),
    ])
    return {"answer": reply.content}

builder = StateGraph(RAGState)
builder.add_node("retrieve", retrieve)
builder.add_node("generate", generate)
builder.add_edge(START, "retrieve")
builder.add_edge("retrieve", "generate")
builder.add_edge("generate", END)

graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "student-1"}}
result = graph.invoke(
    {"question": "Explain Article 370.", "context": "", "answer": ""},
    config=config,
)
print(result["answer"])
```

The `thread_id` in `config` means a later call with the same ID can see the saved state. In production, swap `InMemorySaver` for a database checkpointer such as Postgres or SQLite.

A RAG flow like this can grow with **conditional edges**, for example: "if the answer is not grounded in the context, rewrite the query and retrieve again."

### LangGraph vs. create_agent

| | `create_agent` | LangGraph (custom graph) |
|---|---|---|
| Effort | Minutes | More code |
| Control flow | Model decides, standard loop | You define every step and branch |
| Persistence and human review | Available through agent options | Built in, first-class |
| Best for | Standard tool-using agents | Custom workflows, multi-agent systems, production control |

A common path is to start with `create_agent` and move to a custom LangGraph graph when you need more control.

---

## 13. LangSmith

### What it is

**LangSmith** is LangChain's platform for **observability, debugging, evaluation, and monitoring** of LLM applications. It records every step of a run (model calls, tool calls, retrieval results, latency, tokens, and cost) so you can see what happened and why.

### Main features

| Feature | What it gives you |
|---|---|
| **Tracing** | A tree of every run: prompts, model outputs, tool inputs and outputs, retrieved chunks, timings |
| **Datasets** | Collections of test inputs (and expected outputs) you can reuse |
| **Evaluations** | Scores for runs using custom evaluators (correctness, groundedness, citation accuracy) |
| **Experiments** | Compare prompt or model versions on the same dataset |
| **Monitoring** | Dashboards for latency, errors, token usage, and cost in production |
| **Feedback** | Attach user ratings or labels to runs |

### Turn on tracing

Set environment variables (no code change needed for LangChain and LangGraph):

```bash
export LANGSMITH_TRACING=true
export LANGSMITH_API_KEY="<your-langsmith-api-key>"
export LANGSMITH_PROJECT="constitution-rag"      # optional: groups traces by project
export OPENAI_API_KEY="<your-openai-api-key>"
```

Keep API keys in environment variables or a `.env` file that is not committed to git.

With these variables set, the RAG chain, the agent, and the LangGraph workflow above are traced automatically.

### Trace your own functions

Use the `@traceable` decorator to trace plain Python functions, including non-LangChain code:

```python
from langsmith import traceable

@traceable(name="article_lookup")
def lookup_article(number: str) -> str:
    hits = vector_store.similarity_search(f"Article {number}", k=1)
    return hits[0].page_content if hits else "Not found"

lookup_article("370")
```

Use `tracing_context(enabled=False)` to switch tracing off for a block of code at runtime.

### Evaluate quality with a dataset

A simple evaluation loop: a dataset of questions with expected facts, a target function, and evaluators.

```python
from langsmith import Client

client = Client()

dataset = client.create_dataset("constitution-qa")
client.create_examples(
    dataset_id=dataset.id,
    inputs=[
        {"question": "Explain Article 370."},
        {"question": "Which article protects life and personal liberty?"},
    ],
    outputs=[
        {"must_mention": ["Jammu and Kashmir", "special status"]},
        {"must_mention": ["Article 21"]},
    ],
)
```

You then run your chain against the dataset and attach evaluators (for example, "does the answer cite a page?" or "does it mention the required terms?"). This turns prompt tweaks from guesswork into measured improvements. The LangSmith docs describe the evaluation API in detail; check the current version for exact method names.

### Why LangSmith matters for RAG

When an answer is wrong, the trace shows **which stage failed**:

- Wrong chunks retrieved: fix chunking or retrieval.
- Right chunks, wrong answer: fix the prompt or the model.
- Right answer, slow or expensive: fix the model choice, context size, or number of calls.

---

## 14. How Everything Fits Together

A complete GenAI application for the Constitution of India, combining every topic:

```mermaid
flowchart TB
    U[Student] -->|question| UI[Chat UI]
    UI --> AG[LangGraph / create_agent]
    AG -->|decides| LLM[Model: OpenAI via ChatOpenAI or Responses API]
    LLM -->|tool call| T1[search_constitution tool]
    T1 --> R[Retriever]
    R --> VDB[(Vector DB: Chroma)]
    EMB[Embedding model: text-embedding-3-small] --> VDB
    T1 -.->|optionally exposed as| MCP[MCP server]
    MCP -.-> EXT[Other AI apps and IDEs]
    LLM -->|grounded answer with pages| UI
    AG -.->|traces, evals| LS[LangSmith]
```

Reading the diagram:

1. The **model** (section 2) decides what to do, guided by **prompts** (section 3).
2. When it needs facts, it calls a **tool** (section 8) that runs **semantic search** (section 5) over **embeddings** (section 4) stored in a **vector DB** (section 6). That is **RAG** (section 7).
3. **LangChain** (section 11) supplies the loaders, splitters, embeddings, stores, and tools. **LangGraph** (section 12) controls the workflow and memory.
4. The same search can be published as an **MCP server** (section 9), so other AI apps can use it too.
5. **LangSmith** (section 13) records every run so you can debug and evaluate it.

---

## 15. Glossary

| Term | Meaning |
|---|---|
| **Agent** | A model in a loop that decides which tools to call until it can answer |
| **ANN** | Approximate Nearest Neighbor: fast, slightly inexact vector search |
| **Chunk** | A piece of a document stored and retrieved as one unit |
| **Checkpointer** | Component that saves graph state so runs can resume |
| **Context window** | Maximum tokens the model can read in one request |
| **Embedding** | A vector of numbers representing the meaning of text |
| **Function calling** | The model requests a function with structured arguments; your code runs it |
| **Grounding** | Forcing answers to rely on supplied source text |
| **Hallucination** | A confident but unsupported or false model output |
| **Host (MCP)** | The application that runs MCP clients and the LLM |
| **Hybrid search** | Combining keyword and vector search |
| **JSON-RPC** | The message format MCP uses |
| **LCEL** | LangChain Expression Language: chaining components with `\|` |
| **LLM** | Large Language Model |
| **MCP** | Model Context Protocol: standard for connecting AI apps to tools, resources, and prompts |
| **MCP server** | A program exposing tools, resources, and prompts over MCP |
| **Metadata** | Extra fields stored with a chunk, such as page, source, or article |
| **Prompt engineering** | Designing instructions and examples to get reliable model output |
| **RAG** | Retrieval-Augmented Generation: retrieve your data, add it to the prompt, then generate |
| **Reranker** | Model that re-scores retrieved chunks to pick the best ones |
| **Retriever** | Component that returns relevant documents for a query |
| **Semantic search** | Search by meaning using vector similarity |
| **State (LangGraph)** | The shared data object that flows through graph nodes |
| **System prompt** | Top-level instructions that set the model's role and rules |
| **Temperature** | Randomness setting for model output |
| **Token** | A unit of text the model reads and writes; used for pricing and limits |
| **Tool** | A function the model is allowed to call |
| **Trace** | The recorded tree of steps in one run (LangSmith) |
| **Vector database** | Storage and search engine for embeddings |
