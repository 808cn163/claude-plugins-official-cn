# Diff 审查模板

当演练场用于审查代码差异时使用此模板：git 提交、Pull Request、代码变更，支持交互式逐行评论反馈。

## 布局

```
+-------------------+----------------------------------+
|                   |                                  |
|  提交信息头：     |  Diff 内容                       |
|  • 哈希值         |  （文件与代码块）                |
|  • 提交消息       |  含行号                          |
|  • 作者/日期      |  与 +/- 指示符                   |
|                   |                                  |
+-------------------+----------------------------------+
|  提示词输出面板（固定在右下角）                      |
|  [ 复制全部 ]                                        |
|  以提示词格式展示所有评论                            |
+------------------------------------------------------+
```

Diff 审查演练场以语法高亮方式展示 git 差异。用户点击行可添加评论，这些评论将成为生成代码审查反馈提示词的一部分。

## Diff 审查的控件类型

| 功能 | 控件 | 行为 |
|---|---|---|
| 行内评论 | 点击任意 diff 行 | 在行下方打开文本域 |
| 评论指示器 | 已评论行上的徽章 | 显示哪些行有反馈 |
| 保存/取消 | 评论框中的按钮 | 保留或丢弃评论 |
| 复制提示词 | 提示词面板中的按钮 | 将所有评论复制到剪贴板 |

## Diff 渲染

将 diff 数据解析为结构化格式以供渲染：

```javascript
const diffData = [
  {
    file: \"path/to/file.py\",
    hunks: [
      {
        header: \"@@ -41,13 +41,13 @@ function context\",
        lines: [
          { type: \"context\", oldNum: 41, newNum: 41, content: \"未变更的行\" },
          { type: \"deletion\", oldNum: 42, newNum: null, content: \"被删除的行\" },
          { type: \"addition\", oldNum: null, newNum: 42, content: \"新增的行\" },
        ]
      }
    ]
  }
];
```

## 行类型样式

| 类型 | 背景色 | 文字颜色 | 前缀 |
|---|---|---|---|
| `context` | 透明 | 默认 | ` `（空格） |
| `addition` | 绿色浅色调（浅色 #dafbe1 / 深色 rgba(46,160,67,0.15)） | 绿色（浅色 #1a7f37 / 深色 #7ee787） | `+` |
| `deletion` | 红色浅色调（浅色 #ffebe9 / 深色 rgba(248,81,73,0.15)） | 红色（浅色 #cf222e / 深色 #f85149） | `-` |
| `hunk-header` | 蓝色浅色调（浅色 #ddf4ff） | 蓝色（浅色 #0969da） | `@@` |

## 评论系统

每个 diff 行通过唯一标识符进行评论追踪：

```javascript
const comments = {}; // { lineId: commentText }

function selectLine(lineId, lineEl) {
  // 取消选中之前的行
  document.querySelectorAll('.diff-line.selected').forEach(el =>
    el.classList.remove('selected'));
  document.querySelectorAll('.comment-box.active').forEach(el =>
    el.classList.remove('active'));

  // 选中新行
  lineEl.classList.add('selected');
  document.getElementById(`comment-box-${lineId}`).classList.add('active');
}

function saveComment(lineId) {
  const textarea = document.getElementById(`textarea-${lineId}`);
  const comment = textarea.value.trim();

  if (comment) {
    comments[lineId] = comment;
  } else {
    delete comments[lineId];
  }

  renderDiff(); // 重新渲染以显示评论指示器
  updatePromptOutput();
}
```

## 提示词输出格式

生成结构化的代码审查格式：

```javascript
function updatePromptOutput() {
  const commentKeys = Object.keys(comments);

  if (commentKeys.length === 0) {
    promptContent.innerHTML = '<span class=\"no-comments\">点击任意行以添加评论...</span>';
    return;
  }

  let output = '代码审查意见：\
\
';

  commentKeys.forEach(lineId => {
    const lineEl = document.querySelector(`[data-line-id=\"${lineId}\"]`);
    const file = lineEl.dataset.file;
    const lineNum = lineEl.dataset.lineNum;
    const content = lineEl.dataset.content;

    output += `📍 ${file}:${lineNum}\
`;
    output += `   代码：${content.trim()}\
`;
    output += `   评论：${comments[lineId]}\
\
`;
  });

  promptContent.textContent = output;
}
```

## 行元素的数据属性

在每个行元素上存储元数据以供提示词生成使用：

```html
<div class=\"diff-line addition\"
     data-line-id=\"0-1-5\"
     data-file=\"src/utils/handler.py\"
     data-line-num=\"45\"
     data-content=\"subagent_id = tracker.register()\">
```

## 用真实数据预填充

为特定提交创建 diff 查看器：

1. 运行 `git show <commit> --format=\"%H%n%s%n%an%n%ad\" -p`
2. 将输出解析为 `diffData` 结构
3. 在头部区域包含提交元数据

## 主题支持

同时支持浅色和深色模式：

```css
/* 浅色模式 */
body { background: #f6f8fa; color: #1f2328; }
.file-card { background: #ffffff; border: 1px solid #d0d7de; }
.diff-line.addition { background: #dafbe1; }
.diff-line.deletion { background: #ffebe9; }

/* 深色模式 */
body { background: #0d1117; color: #c9d1d9; }
.file-card { background: #161b22; border: 1px solid #30363d; }
.diff-line.addition { background: rgba(46, 160, 67, 0.15); }
.diff-line.deletion { background: rgba(248, 81, 73, 0.15); }
```

## 交互功能

- **悬停提示：** 悬停行时显示"点击以评论"提示文字
- **评论指示器：** 已保存评论的行显示徽章（💬）
- **Toast 通知：** 复制时显示"已复制到剪贴板!"反馈
- **编辑已有评论：** 允许编辑之前保存的评论

## 示例主题

- Git 提交审查（单次提交的 diff 与逐行评论）
- Pull Request 审查（多个提交，文件级与行级评论）
- 代码差异对比（重构前后的对比）
- 合并冲突解决（展示两个版本并添加注释）
- 代码审计（安全审查，按行标注问题）
