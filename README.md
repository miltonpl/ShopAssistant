# ShopAssistant

**GlintAI** is an iOS demo of an in-store shopping assistant, **Sparky**, built on Apple's on-device [FoundationModels](https://developer.apple.com/documentation/foundationmodels) framework. It shows multi-step tool chaining, and builds the same chat screen twice to compare TCA with MVVM.

![Demo of GlintAI](demos/glint_demo.gif)

## Requirements

- Xcode 26 or later
- iOS 26.5 or later
- A device or simulator where Apple Intelligence is enabled and its model is downloaded
- Swift 5 language mode, with `MainActor` default actor isolation

## Run it

1. Open `GlintAI/GlintAI.xcodeproj`. Xcode resolves the [Composable Architecture](https://github.com/pointfreeco/swift-composable-architecture) package.
2. Select the `GlintAI` scheme and a destination, then run.
3. Choose **TCA chat** or **MVVM chat**, and try "tacos for dinner" or "dinosaur party".

The TCA chat preview uses a mock agent, so it needs no model.

## Project layout

```
GlintAI/GlintAI/
  App/        App entry point and root view
  Models/     Product, ChatMessage, AgentEvent
  Catalog/    Mock store catalog and search
  Agents/     ShoppingAgentServices protocol and its two implementations
  Tools/      FoundationModels tools: catalog search and price check
  Features/
    Welcome/  Entry screen
    ChatTCA/  Chat screen with the Composable Architecture
    ChatMVVM/ Chat screen with a view model
  SharedUI/   Chat bubble, product card, typing indicator
```

## How a request flows

```
View → reducer (TCA) or view model (MVVM) → agent → tools → catalog
```

An agent returns one stream per request. Each `AgentEvent` is either `.text`, the full response so far, or `.products`, the items the tools found. Product cards appear when the response finishes.

## Tool chaining

| Agent | Pattern | Who decides the order |
|---|---|---|
| [`AutonomousShoppingAgent`](GlintAI/GlintAI/Agents/AutonomousShoppingAgent.swift) | Automatic tool loop | The model calls tools as it needs them |
| [`StreamingShoppingAgent`](GlintAI/GlintAI/Agents/StreamingShoppingAgent.swift) | Explicit sequential chaining | The code: search, then price check, then the model writes the reply |

The tools are [`StoreCatalogTool`](GlintAI/GlintAI/Tools/StoreCatalogTool.swift), which returns matching item IDs, and [`PriceCheckTool`](GlintAI/GlintAI/Tools/PriceCheckTool.swift), which returns their details.

## TCA and MVVM

Both screens share the models, agents and message views, so the difference is in state management.

| | TCA | MVVM |
|---|---|---|
| State | `ChatAgentFeature.State` | `@Published` properties on `StreamingChatViewModel` |
| Changes | Actions handled by a reducer | Methods on the view model |
| Agent injection | `ShoppingAgentClient` dependency | Created by the view model |
| Chat history | Kept while the app runs | Reset when you leave the screen |
| Agent choice | Explicit chaining only | Toolbar toggle for both agents |

## Limits

- The catalog is a small in-memory mock, and search is simple word matching.
- **Add to Cart** does nothing.
- There is no test target.

## License

Proprietary, built to demonstrate on-device machine learning workflows with Apple's frameworks.
