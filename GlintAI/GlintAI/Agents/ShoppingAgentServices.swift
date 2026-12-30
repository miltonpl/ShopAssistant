protocol ShoppingAgentServices {
    /// Processes the prompt and streams back text and products for this request only.
    func processRequest(_ prompt: String) -> AsyncThrowingStream<AgentEvent, Error>
}
