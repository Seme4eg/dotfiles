# caveman: local llm proxy (compression, routing) + claude/codex native wiring
# idempotent: re-run to install, update or repair

# cli, in its own npm prefix
npm install --global --prefix "$CAVEMAN_HOME/cli" @caveman-ai/cli@latest

# signed runtime binaries (proxy, engine, mcp, mem, ...) into $CAVEMAN_HOME/bin
caveman setup --install

# hooks, mcp server and proxy routing in claude settings.json / codex config.toml
# codex: after first wiring, open /hooks in codex once and trust caveman hooks
caveman setup --agent-native claude
caveman setup --agent-native codex
