# 小芽 · 幼儿英语启蒙

[家庭试玩指南](Docs/小芽2.1_家庭试玩.md) · [本地看短片](design/theater.html) · [制作和验证步骤](scripts/theater/README.md)

应用在 [xiaoya_l0](xiaoya_l0) 目录。用 Flutter 启动后，点首页小鸡按进度学习，或从底部书本、星星、播放键、耳机和花朵自由探索。首页右上角齿轮进入家长区。

```sh
cd xiaoya_l0
flutter pub get
flutter run
```

课程包由原始 JSON 和 [扩展课程](xiaoya_l0/lib/data/extra_lessons.dart) 共同组成。点读词表在 [picture_book.dart](xiaoya_l0/lib/core/picture_book.dart)，短片、时间轴和海报在 [assets/movies](xiaoya_l0/assets/movies)。素材已随工程提供，无需先重建短片。
