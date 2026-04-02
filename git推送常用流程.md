# Git 推送远程仓库常用流程

适用于新项目或拷贝老项目后，快速推送到远程 Git 仓库。

---

## 1. 初始化本地仓库（如未初始化）
```bash
git init
```

## 2. 添加所有文件到暂存区
```bash
git add .
```

## 3. 提交到本地仓库
```bash
git commit -m "初始化项目"
```

## 4. 关联远程仓库
> 替换为你自己的远程仓库地址
```bash
git remote add origin https://gitee.com/yourname/your-repo.git
```

### 如果提示 `remote origin already exists.`
查看当前远程仓库：
```bash
git remote -v
```
修改远程仓库地址：
```bash
git remote set-url origin https://gitee.com/yourname/your-repo.git
```

## 5. 推送到远程仓库
> master/main 根据实际分支名选择
```bash
git push -u origin master
```

---

## 常见问题
- **首次推送需加 `-u` 参数**，后续可直接 `git push`。
- **如需更换远程仓库地址**，用 `git remote set-url origin 新地址`。
- **如遇报错**，优先查看报错信息并搜索或咨询。

---

> 本文档可直接复制到新项目，快速完成 Git 推送配置。 