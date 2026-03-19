# JSON 模式

本文档定义了 skill-creator 使用的 JSON 模式。

---

## evals.json

定义技能的评估用例。位于技能目录下的 `evals/evals.json`。

```json
{
  "skill_name": "example-skill",
  "evals": [
    {
      "id": 1,
      "prompt": "用户的示例提示词",
      "expected_output": "预期结果的描述",
      "files": ["evals/files/sample1.pdf"],
      "expectations": [
        "输出包含 X",
        "技能使用了脚本 Y"
      ]
    }
  ]
}
```

**字段说明：**
- `skill_name`：与技能 frontmatter 中的名称匹配
- `evals[].id`：唯一整数标识符
- `evals[].prompt`：要执行的任务
- `evals[].expected_output`：成功的人类可读描述
- `evals[].files`：可选的输入文件路径列表（相对于技能根目录）
- `evals[].expectations`：可验证陈述的列表

---

## history.json

在改进模式下跟踪版本演进。位于工作区根目录。

```json
{
  "started_at": "2026-01-15T10:30:00Z",
  "skill_name": "pdf",
  "current_best": "v2",
  "iterations": [
    {
      "version": "v0",
      "parent": null,
      "expectation_pass_rate": 0.65,
      "grading_result": "baseline",
      "is_current_best": false
    },
    {
      "version": "v1",
      "parent": "v0",
      "expectation_pass_rate": 0.75,
      "grading_result": "won",
      "is_current_best": false
    },
    {
      "version": "v2",
      "parent": "v1",
      "expectation_pass_rate": 0.85,
      "grading_result": "won",
      "is_current_best": true
    }
  ]
}
```

**字段说明：**
- `started_at`：改进开始时的 ISO 时间戳
- `skill_name`：正在改进的技能名称
- `current_best`：最佳表现者的版本标识符
- `iterations[].version`：版本标识符（v0、v1……）
- `iterations[].parent`：派生自的父版本
- `iterations[].expectation_pass_rate`：评分中的通过率
- `iterations[].grading_result`："baseline"（基准）、"won"（获胜）、"lost"（失败）或 "tie"（平局）
- `iterations[].is_current_best`：是否为当前最佳版本

---

## grading.json

评分器智能体的输出。位于 `<run-dir>/grading.json`。

```json
{
  "expectations": [
    {
      "text": "输出包含名字'John Smith'",
      "passed": true,
      "evidence": "在执行记录第三步中找到：'提取的姓名：John Smith、Sarah Johnson'"
    },
    {
      "text": "电子表格在 B10 单元格中有 SUM 公式",
      "passed": false,
      "evidence": "未创建电子表格。输出是一个文本文件。"
    }
  ],
  "summary": {
    "passed": 2,
    "failed": 1,
    "total": 3,
    "pass_rate": 0.67
  },
  "execution_metrics": {
    "tool_calls": {
      "Read": 5,
      "Write": 2,
      "Bash": 8
    },
    "total_tool_calls": 15,
    "total_steps": 6,
    "errors_encountered": 0,
    "output_chars": 12450,
    "transcript_chars": 3200
  },
  "timing": {
    "executor_duration_seconds": 165.0,
    "grader_duration_seconds": 26.0,
    "total_duration_seconds": 191.0
  },
  "claims": [
    {
      "claim": "表单有 12 个可填写字段",
      "type": "factual",
      "verified": true,
      "evidence": "在 field_info.json 中统计了 12 个字段"
    }
  ],
  "user_notes_summary": {
    "uncertainties": ["使用了 2023 年数据，可能已过时"],
    "needs_review": [],
    "workarounds": ["对不可填写字段退回使用文字叠加方式"]
  },
  "eval_feedback": {
    "suggestions": [
      {
        "assertion": "输出包含名字'John Smith'",
        "reason": "包含该姓名的虚构文档也会通过"
      }
    ],
    "overall": "断言只检查存在性而非正确性。"
  }
}
```

**字段说明：**
- `expectations[]`：带证据的已评分预期结果
- `summary`：汇总的通过/失败计数
- `execution_metrics`：工具使用情况和输出大小（来自执行器的 metrics.json）
- `timing`：实际时钟计时（来自 timing.json）
- `claims`：从输出中提取并验证的声明
- `user_notes_summary`：执行器标记的问题
- `eval_feedback`：（可选）对评估的改进建议，仅在评分器发现值得提出的问题时才出现

---

## metrics.json

执行器智能体的输出。位于 `<run-dir>/outputs/metrics.json`。

```json
{
  "tool_calls": {
    "Read": 5,
    "Write": 2,
    "Bash": 8,
    "Edit": 1,
    "Glob": 2,
    "Grep": 0
  },
  "total_tool_calls": 18,
  "total_steps": 6,
  "files_created": ["filled_form.pdf", "field_values.json"],
  "errors_encountered": 0,
  "output_chars": 12450,
  "transcript_chars": 3200
}
```

**字段说明：**
- `tool_calls`：按工具类型统计的调用次数
- `total_tool_calls`：所有工具调用的总和
- `total_steps`：主要执行步骤的数量
- `files_created`：已创建的输出文件列表
- `errors_encountered`：执行期间遇到的错误数量
- `output_chars`：输出文件的总字符数
- `transcript_chars`：执行记录的字符数

---

## timing.json

一次运行的实际时钟计时。位于 `<run-dir>/timing.json`。

**如何捕获：** 当子智能体任务完成时，任务通知中包含 `total_tokens` 和 `duration_ms`。请立即保存这些数据——它们不会持久化到其他地方，事后无法恢复。

```json
{
  "total_tokens": 84852,
  "duration_ms": 23332,
  "total_duration_seconds": 23.3,
  "executor_start": "2026-01-15T10:30:00Z",
  "executor_end": "2026-01-15T10:32:45Z",
  "executor_duration_seconds": 165.0,
  "grader_start": "2026-01-15T10:32:46Z",
  "grader_end": "2026-01-15T10:33:12Z",
  "grader_duration_seconds": 26.0
}
```

---

## benchmark.json

基准测试模式的输出。位于 `benchmarks/<timestamp>/benchmark.json`。

```json
{
  "metadata": {
    "skill_name": "pdf",
    "skill_path": "/path/to/pdf",
    "executor_model": "claude-sonnet-4-20250514",
    "analyzer_model": "most-capable-model",
    "timestamp": "2026-01-15T10:30:00Z",
    "evals_run": [1, 2, 3],
    "runs_per_configuration": 3
  },

  "runs": [
    {
      "eval_id": 1,
      "eval_name": "Ocean",
      "configuration": "with_skill",
      "run_number": 1,
      "result": {
        "pass_rate": 0.85,
        "passed": 6,
        "failed": 1,
        "total": 7,
        "time_seconds": 42.5,
        "tokens": 3800,
        "tool_calls": 18,
        "errors": 0
      },
      "expectations": [
        {"text": "...", "passed": true, "evidence": "..."}
      ],
      "notes": [
        "使用了 2023 年数据，可能已过时",
        "对不可填写字段退回使用文字叠加方式"
      ]
    }
  ],

  "run_summary": {
    "with_skill": {
      "pass_rate": {"mean": 0.85, "stddev": 0.05, "min": 0.80, "max": 0.90},
      "time_seconds": {"mean": 45.0, "stddev": 12.0, "min": 32.0, "max": 58.0},
      "tokens": {"mean": 3800, "stddev": 400, "min": 3200, "max": 4100}
    },
    "without_skill": {
      "pass_rate": {"mean": 0.35, "stddev": 0.08, "min": 0.28, "max": 0.45},
      "time_seconds": {"mean": 32.0, "stddev": 8.0, "min": 24.0, "max": 42.0},
      "tokens": {"mean": 2100, "stddev": 300, "min": 1800, "max": 2500}
    },
    "delta": {
      "pass_rate": "+0.50",
      "time_seconds": "+13.0",
      "tokens": "+1700"
    }
  },

  "notes": [
    "断言'输出是 PDF 文件'在两种配置中均 100% 通过——可能无法区分技能价值",
    "评估 3 表现出高度方差（50% ± 40%）——可能不稳定或依赖于模型",
    "无技能运行在表格提取预期结果上持续失败",
    "技能平均增加 13 秒执行时间，但将通过率提高了 50%"
  ]
}
```

**字段说明：**
- `metadata`：关于基准测试运行的信息
  - `skill_name`：技能名称
  - `timestamp`：基准测试运行的时间
  - `evals_run`：评估名称或 ID 的列表
  - `runs_per_configuration`：每个配置的运行次数（例如 3）
- `runs[]`：各次运行的结果
  - `eval_id`：数字评估标识符
  - `eval_name`：人类可读的评估名称（在查看器中用作章节标题）
  - `configuration`：必须为 `"with_skill"` 或 `"without_skill"`（查看器使用此确切字符串进行分组和颜色编码）
  - `run_number`：整数运行编号（1、2、3……）
  - `result`：包含 `pass_rate`、`passed`、`total`、`time_seconds`、`tokens`、`errors` 的嵌套对象
- `run_summary`：按配置统计的汇总数据
  - `with_skill` / `without_skill`：各包含带 `mean` 和 `stddev` 字段的 `pass_rate`、`time_seconds`、`tokens` 对象
  - `delta`：差值字符串，如 `"+0.50"`、`"+13.0"`、`"+1700"`
- `notes`：来自分析器的自由格式观察结果

**重要提示：** 查看器按字段名精确读取。使用 `config` 而非 `configuration`，或将 `pass_rate` 放在运行的顶层而非嵌套在 `result` 下，会导致查看器显示空/零值。手动生成 benchmark.json 时，请始终参考此模式。

---

## comparison.json

盲测对比器智能体的输出。位于 `<run-dir>/comparison.json`。

```json
{
  "winner": "A",
  "reasoning": "输出 A 提供了完整的解决方案，格式正确且包含所有必填字段。输出 B 缺少日期字段且存在格式不一致问题。",
  "rubric": {
    "A": {
      "content": {
        "correctness": 5,
        "completeness": 5,
        "accuracy": 4
      },
      "structure": {
        "organization": 4,
        "formatting": 5,
        "usability": 4
      },
      "content_score": 4.7,
      "structure_score": 4.3,
      "overall_score": 9.0
    },
    "B": {
      "content": {
        "correctness": 3,
        "completeness": 2,
        "accuracy": 3
      },
      "structure": {
        "organization": 3,
        "formatting": 2,
        "usability": 3
      },
      "content_score": 2.7,
      "structure_score": 2.7,
      "overall_score": 5.4
    }
  },
  "output_quality": {
    "A": {
      "score": 9,
      "strengths": ["完整解决方案", "格式良好", "所有字段齐全"],
      "weaknesses": ["标题处有轻微样式不一致"]
    },
    "B": {
      "score": 5,
      "strengths": ["可读输出", "正确的基本结构"],
      "weaknesses": ["缺少日期字段", "格式不一致", "数据提取不完整"]
    }
  },
  "expectation_results": {
    "A": {
      "passed": 4,
      "total": 5,
      "pass_rate": 0.80,
      "details": [
        {"text": "输出包含姓名", "passed": true},
        {"text": "输出包含日期", "passed": true},
        {"text": "格式为 PDF", "passed": true},
        {"text": "包含签名", "passed": false},
        {"text": "文字可读", "passed": true}
      ]
    },
    "B": {
      "passed": 3,
      "total": 5,
      "pass_rate": 0.60,
      "details": [
        {"text": "输出包含姓名", "passed": true},
        {"text": "输出包含日期", "passed": false},
        {"text": "格式为 PDF", "passed": true},
        {"text": "包含签名", "passed": false},
        {"text": "文字可读", "passed": true}
      ]
    }
  }
}
```

**字段说明：**
- `winner`："A"、"B" 或 "TIE"
- `reasoning`：清晰解释为何选择获胜者
- `rubric`：每个输出的结构化评分标准评估
  - `content`：内容标准得分（正确性、完整性、准确性）
  - `structure`：结构标准得分（组织性、格式化、可用性）
  - `content_score`：内容标准的平均分（1-5）
  - `structure_score`：结构标准的平均分（1-5）
  - `overall_score`：换算为 1-10 的综合得分
- `output_quality`：质量评估摘要，含 `score`（1-10）、`strengths`、`weaknesses`
- `expectation_results`：（仅在提供预期结果时）按输出列出的通过/失败详情

---

## analysis.json

事后分析器智能体的输出。位于 `<run-dir>/analysis.json`。

```json
{
  "comparison_summary": {
    "winner": "A",
    "winner_skill": "path/to/winner/skill",
    "loser_skill": "path/to/loser/skill",
    "comparator_reasoning": "对比器选择获胜者的原因摘要"
  },
  "winner_strengths": [
    "针对多页文档处理的清晰分步说明",
    "包含了能捕获格式错误的验证脚本",
    "关于 OCR 失败时的回退行为有明确指引"
  ],
  "loser_weaknesses": [
    "模糊的说明'适当处理文档'导致了不一致的行为",
    "没有验证脚本，智能体不得不即兴发挥并出现错误",
    "没有关于 OCR 失败的指引，智能体放弃而未尝试替代方案"
  ],
  "instruction_following": {
    "winner": {
      "score": 9,
      "issues": ["轻微：跳过了可选的日志记录步骤"]
    },
    "loser": {
      "score": 6,
      "issues": [
        "未使用技能的格式化模板",
        "自创方法而非遵循第三步",
        "遗漏了'始终验证输出'的说明"
      ]
    }
  },
  "improvement_suggestions": [
    {
      "priority": "high",
      "category": "instructions",
      "suggestion": "将'适当处理文档'替换为明确步骤：1) 提取文本，2) 识别章节，3) 按模板格式化",
      "expected_impact": "将消除导致不一致行为的歧义"
    },
    {
      "priority": "high",
      "category": "tools",
      "suggestion": "添加类似获胜者技能验证方法的 validate_output.py 脚本",
      "expected_impact": "将在最终输出前捕获格式错误"
    },
    {
      "priority": "medium",
      "category": "error_handling",
      "suggestion": "添加回退说明：'若 OCR 失败，尝试：1) 不同分辨率，2) 图像预处理，3) 手动提取'",
      "expected_impact": "将防止在处理困难文档时过早失败"
    }
  ],
  "transcript_insights": {
    "winner_execution_pattern": "读取技能 -> 遵循5步流程 -> 使用验证脚本 -> 修复2个问题 -> 产出输出",
    "loser_execution_pattern": "读取技能 -> 方法不明确 -> 尝试3种不同方法 -> 无验证 -> 输出有错误"
  }
}
```

**字段说明：**
- `comparison_summary`：对比结果的摘要，含获胜者/失败者技能路径
- `winner_strengths`：获胜者技能优势的具体描述列表
- `loser_weaknesses`：导致失败者表现较差的具体问题列表
- `instruction_following`：每个技能的说明遵循评分（1-10）及具体问题
- `improvement_suggestions`：按优先级排列的可操作改进建议
  - `priority`："high"（高）、"medium"（中）或 "low"（低）
  - `category`："instructions"、"tools"、"examples"、"error_handling"、"structure" 或 "references"
  - `suggestion`：具体的改进描述
  - `expected_impact`：预期对结果的影响
- `transcript_insights`：描述获胜者和失败者执行模式的自由文本