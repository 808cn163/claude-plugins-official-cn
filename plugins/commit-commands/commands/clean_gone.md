---
description: 清理所有标记为 [gone] 的 git 分支（即已在远端删除但仍存在于本地的分支），包括移除关联的工作树。
---

## 你的任务

你需要执行以下 bash 命令，清理已从远端仓库删除的过时本地分支。

## 执行命令

1. **首先，列出所有分支以识别标记为 [gone] 状态的分支**
   执行以下命令：
   ```bash
   git branch -v
   ```

   注意：带有 '+' 前缀的分支存在关联工作树，必须在删除分支前先移除工作树。

2. **然后，识别需要为 [gone] 分支移除的工作树**
   执行以下命令：
   ```bash
   git worktree list
   ```

3. **最后，移除工作树并删除 [gone] 分支（同时处理普通分支和工作树分支）**
   执行以下命令：
   ```bash
   # 处理所有 [gone] 分支，如有 '+' 前缀则去除
   git branch -v | grep '\[gone\]' | sed 's/^[+* ]//' | awk '{print $1}' | while read branch; do
     echo "Processing branch: $branch"
     # 查找并移除关联工作树（如存在）
     worktree=$(git worktree list | grep "\\[$branch\\]" | awk '{print $1}')
     if [ ! -z "$worktree" ] && [ "$worktree" != "$(git rev-parse --show-toplevel)" ]; then
       echo "  Removing worktree: $worktree"
       git worktree remove --force "$worktree"
     fi
     # 删除分支
     echo "  Deleting branch: $branch"
     git branch -D "$branch"
   done
   ```

## 预期结果

执行以上命令后，你将：

- 看到所有本地分支及其状态的列表
- 识别并移除与 [gone] 分支关联的工作树
- 删除所有标记为 [gone] 的分支
- 获得已移除的工作树和分支的反馈信息

若没有分支标记为 [gone]，则报告无需清理。
