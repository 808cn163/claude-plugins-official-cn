---
description: 显示各种测试场景的 Stripe 测试卡号
argument-hint: [scenario]
---

# 测试卡号参考

提供 Stripe 测试卡号的快速参考：

1. 若提供了场景参数（如 "declined"、"3dsecure"、"fraud"），则显示该场景对应的测试卡
2. 否则，按类别展示最常用的测试卡：
   - 支付成功（默认卡）
   - 需要 3D Secure 身份验证
   - 通用拒绝
   - 特定拒绝原因（insufficient_funds、lost_card 等）
3. 每张卡展示以下信息：
   - 卡号（带空格格式）
   - 预期行为
   - 有效期/CVC 说明（任意未来日期及任意三位 CVC）
4. 使用清晰的视觉标识（✓ 表示成功，⚠️ 表示需要验证，✗ 表示拒绝）
5. 说明这些卡号仅在测试模式下有效
6. 提供完整测试文档链接：https://docs.stripe.com/testing.md

若用户当前正在编写测试代码，可主动提出使用这些卡号生成测试用例。
