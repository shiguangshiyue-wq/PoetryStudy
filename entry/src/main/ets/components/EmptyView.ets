@Component
export struct EmptyView {
  @Prop title: ResourceStr = '暂无数据';
  @Prop subtitle: ResourceStr = '';
  @Prop icon: string = '📝';
  @Prop actionText: ResourceStr = '';
  onAction: () => void = () => {};

  build() {
    Column({ space: 12 }) {
      Text(this.icon)
        .fontSize(48)
      Text(this.title)
        .fontSize(16)
        .fontColor('#999999')
      if (this.subtitle !== '') {
        Text(this.subtitle)
          .fontSize(13)
          .fontColor('#BBBBBB')
          .textAlign(TextAlign.Center)
      }
      if (this.actionText !== '') {
        Button(this.actionText)
          .fontSize(14)
          .height(36)
          .backgroundColor('#5D4F92')
          .onClick(() => {
            this.onAction();
          })
      }
    }
    .width('100%')
    .padding({ top: 60, bottom: 60, left: 24, right: 24 })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
