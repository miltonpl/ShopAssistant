/// What an agent emits while it handles one request.
enum AgentEvent {
    /// The full response so far, not a delta.
    case text(String)
    /// Products found by the tools.
    case products([Product])
}
