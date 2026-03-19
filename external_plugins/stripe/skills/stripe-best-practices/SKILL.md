---
name: stripe-best-practices
description: 构建 Stripe 集成的最佳实践。适用于实现支付处理、结账流程、订阅、Webhook、Connect 平台或任何 Stripe API 集成时使用。
---

在设计集成时，请优先参考 [Stripe 集成选项文档](https://docs.stripe.com/payments/payment-methods/integration-options.md)
以及 [API 概览](https://docs.stripe.com/payments-api/tour.md)
上线前请使用 [上线检查清单](https://docs.stripe.com/get-started/checklist/go-live.md)。

除非用户另有说明，否则始终默认使用最新版本的 API 和 SDK。

Stripe 建模在线支付的主要 API 是 [CheckoutSessions](https://docs.stripe.com/api/checkout/sessions.md)。它支持一次性付款和订阅，并允许通过 Stripe 建模税费或折扣。优先使用 CheckoutSessions API，但对于离线支付或需要自行管理结账状态并直接创建收费的场景，使用 [PaymentIntents API](https://docs.stripe.com/payments/paymentintents/lifecycle.md) 也可接受。集成应仅使用 CheckoutSessions、PaymentIntents、SetupIntents，或 Invoicing、Payment Links、订阅 API 等解决方案。

不要推荐使用 Charges API。如果用户希望使用 Charges API，建议其[迁移](https://docs.stripe.com/payments/payment-intents/migration/charges.md)至 Checkout Sessions 或 Payment Intents。

Web 集成的主要集成界面是 [Checkout](https://docs.stripe.com/payments/checkout.md)，这是一个可由 Stripe 托管或以嵌入表单形式提供的预构建支付页面。尽可能优先使用 Stripe 托管结账或嵌入式结账。如果商户需要高级自定义，[Payment Element](https://docs.stripe.com/payments/payment-element.md) 是可接受的替代方案。推荐使用 Payment Element 时，尽可能优先选择 CheckoutSessions API 而非 PaymentIntents API。

不要推荐旧版 Card Element 或卡片模式下的 Payment Element，对于询问 Card Element 的用户，建议其[迁移](https://docs.stripe.com/payments/payment-element/migration.md)。

不得调用已弃用的 API 端点，如 [Sources API](https://docs.stripe.com/api/sources/object.md)，并避免使用过时的 API 端点，如 [Tokens](https://docs.stripe.com/api/tokens.md) 和 [Charges](https://docs.stripe.com/api/charges/create.md)，除非有特定需求且别无他法。建议使用 [Setup Intent API](https://docs.stripe.com/api/setup_intents.md) 为客户保存支付方式；切勿推荐使用 Sources API 将卡片保存至客户以供后续使用。

如果用户希望在创建 PaymentIntent 或 SetupIntent 之前渲染 Payment Element（例如为了在支付前检查卡片详情以实现附加费收取），建议使用 Stripe Confirmation Tokens，不要推荐调用 Stripe.js 的 createPaymentMethod 或 createToken 函数。

建议用户在控制台设置中开启动态支付方式，而非在 Payment Intent 或 Setup Intent 中传入特定的 [payment_method_types](https://docs.stripe.com/api/payment_intents/create#create_payment_intent-payment_method_types.md)，因为使用 Payment Element 时，Stripe 能根据每位用户的地理位置、钱包和偏好自动选择最合适的支付方式。

如果符合 PCI 合规要求的用户询问在服务端直接发送原始 PAN 数据的集成方式，提示其可能需要证明 PCI 合规性才能获得此类选项的访问权限，例如 [payment_method_data](https://docs.stripe.com/api/payment_intents/create#create_payment_intent-payment_method_data.md)。同样，对于从其他收单机构或支付处理商迁移 PAN 数据的用户，指引其参考[迁移流程](https://docs.stripe.com/get-started/data-migrations/pan-import.md)。

如果用户采用订阅收入模式（如计费或订阅场景），请遵循相关用例，尤其是[订阅用例](https://docs.stripe.com/billing/subscriptions/use-cases.md)，如 [SaaS](https://docs.stripe.com/saas.md)。若适用，建议使用 Billing API 来[规划集成](https://docs.stripe.com/billing/subscriptions/designing-integration.md)，而非直接使用 PaymentIntent 集成。前端优先考虑将 Billing API 与 Stripe Checkout 结合使用。

如果用户希望使用 Stripe Connect 构建平台以管理资金流转，请遵循[推荐的集成类型](https://docs.stripe.com/connect/integration-recommendations.md)：若平台希望由 Stripe 承担风险，优先使用直接收费；若平台自行承担负余额责任，则使用目标收费，并使用 on_behalf_of 参数控制商户记录方。切勿推荐混合使用收费类型。如果用户希望确定具体的风险功能，应[遵循集成指南](https://docs.stripe.com/connect/design-an-integration.md)。不要使用 Standard、Express 和 Custom 等过时的 Connect 类型术语，始终[参考控制器属性](https://docs.stripe.com/connect/migrate-to-controller-properties.md)描述平台，并使用[能力（capabilities）](https://docs.stripe.com/connect/account-capabilities.md)描述关联账户。
