import { WrongQuestion } from '../entity/WrongQuestion';
import { DateUtil } from '../common/DateUtil';
import { Constant } from '../common/Constant';

@Component
export struct WrongItem {
  @Prop wrong: WrongQuestion = new WrongQuestion();
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;
  onToggleMastered: (w: WrongQuestion) => void = () => {};
  onDelete: (w: WrongQuestion) => void = () => {};

  build() {
    Column({ space: 10 }) {
      Row({ space: 8 }) {
        Text(this.typeLabel())
          .fontSize(12)
          .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .backgroundColor(this.darkMode ? '#2A2440' : '#EDE9F8')
          .borderRadius(4)
        Text(DateUtil.formatDate(this.wrong.createdAt))
          .fontSize(12)
          .fontColor('#999999')
          .layoutWeight(1)
        if (this.wrong.mastered) {
          Text('已掌握')
            .fontSize(12)
            .fontColor(Color.White)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .backgroundColor('#4CAF50')
            .borderRadius(4)
        } else {
          Text('未掌握')
            .fontSize(12)
            .fontColor(Color.White)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .backgroundColor('#FF9800')
            .borderRadius(4)
        }
      }
      .width('100%')

      Text(this.wrong.question)
        .fontSize(15)
        .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
        .lineHeight(24)
        .width('100%')

      Column({ space: 6 }) {
        Row({ space: 6 }) {
          Text('我的答案：')
            .fontSize(13)
            .fontColor('#999999')
          Text(this.wrong.userAnswer)
            .fontSize(13)
            .fontColor('#F44336')
            .decoration({ type: TextDecorationType.LineThrough, color: '#F44336' })
        }
        Row({ space: 6 }) {
          Text('正确答案：')
            .fontSize(13)
            .fontColor('#999999')
          Text(this.wrong.correctAnswer)
            .fontSize(13)
            .fontColor('#4CAF50')
            .fontWeight(FontWeight.Bold)
        }
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      Row({ space: 16 }) {
        Button(this.wrong.mastered ? '取消掌握' : '标记已掌握')
          .fontSize(13)
          .height(32)
          .backgroundColor(this.wrong.mastered ? '#999999' : '#4CAF50')
          .onClick(() => {
            this.onToggleMastered(this.wrong);
          })
        Button('删除')
          .fontSize(13)
          .height(32)
          .backgroundColor('#F44336')
          .onClick(() => {
            this.onDelete(this.wrong);
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.End)
    }
    .width('100%')
    .padding(14)
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#0D000000', offsetY: 1 })
  }

  private typeLabel(): string {
    if (this.wrong.questionType === 'fill_blank') {
      return '填空题';
    }
    if (this.wrong.questionType === 'author_choice') {
      return '作者题';
    }
    return '朝代题';
  }
}
