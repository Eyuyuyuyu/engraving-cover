# Engraving Cover · 黑白版画封面

给 Codex 一篇文章、一本书的名字，或一句还没成形的想法。它会提炼一个视觉隐喻，生成黑白版画，再把标题排在黑底上。也可以只要无字插画。

<img src="references/cover.png" width="440" alt="示例封面，圆规沿着画出的圆勾勒出齿轮">

## 安装

在终端运行以下命令，然后新开一个 Codex 会话。已有同名目录时先检查本地版本。

```sh
mkdir -p ~/.agents/skills
git clone https://github.com/Eyuyuyuyu/engraving-cover.git ~/.agents/skills/engraving-cover
```

## 试一试

- **文章**　`$engraving-cover 给这篇文章做 16:9 封面`，随后粘贴正文或附上文件。
- **书名**　`$engraving-cover 《科学与工程的艺术：学会学习》，中英双语，1:1`
- **想法**　`$engraving-cover 越想抓紧时间，时间越容易从手里溜走。3:4，无字。`

默认方图。可一次指定多个比例，支持 1:1、16:9、9:16、4:3、3:4。要沿用旧插画，请附上原画。

## 本地试排

创作新插画需要支持生图的助手。附带的排版脚本使用 macOS、Swift 和 AppKit，无需额外字体。其他系统可以依照 [SKILL.md](SKILL.md) 使用可用的排版工具，效果可能不同。

在仓库根目录试排自带示例，不消耗生图额度。

```sh
swift scripts/render.swift references/engraving.png '科学与工程的艺术：学会学习' 'The Art of Doing Science and Engineering|Learning to Learn' 1:1 cover.png
```

标题中的竖线表示换行，只需要主标题时把副标题参数写成 `''`。示例图由 AI 生成并用脚本排版。

[MIT License](LICENSE)
