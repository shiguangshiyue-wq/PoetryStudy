import { QuizQuestion } from '../model/QuizModel';
import { Constant } from '../common/Constant';

@Component
export struct QuizItem {
  @Prop question: QuizQuestion = new QuizQuestion();
  @Prop selectedIndex: number = -1;
  @Prop index: number = 0;
  @Prop total: number = 0;
  @Prop readonly: boolean = false;
  @Prop showResult: boolean = false;
  @Prop correctIndex: number = -1;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;
  onSelectOption: (qIdx: number, optIdx: number) => void = () => {};

  build() {
    Column({ space: 14 }) {
      Row({ space: 8 }) {
        Text(`第 ${this.index + 1}/${this.total} 题`)
          .fontSize(13)
          .fontColor('#999999')
        Text(this.typeLabel())
          .fontSize(12)
          .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .backgroundColor(this.darkMode ? '#2A2440' : '#EDE9F8')
          .borderRadius(4)
      }
      .width('100%')

      Text(this.question.question)
        .fontSize(16)
        .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
        .lineHeight(26)
        .width('100%')
        .textAlign(TextAlign.Start)

      Column({ space: 10 }) {
        ForEach(this.question.options, (opt: string, idx: number) => {
          Row({ space: 10 }) {
            Text(String.fromCharCode(65 + idx))
              .fontSize(13)
              .fontColor(this.bulletTextColor(idx))
              .width(26)
              .height(26)
              .textAlign(TextAlign.Center)
              .borderRadius(13)
              .backgroundColor(this.bulletBgColor(idx))
            Text(opt)
              .fontSize(15)
              .fontColor(this.optTextColor(idx))
              .layoutWeight(1)
            if (this.showResult && idx === this.correctIndex) {
              Text('正确答案')
                .fontSize(10)
                .fontColor('#4CAF50')
            } else if (this.showResult && idx === this.selectedIndex) {
              Text('你的选择')
                .fontSize(10)
                .fontColor('#F44336')
            }
          }
          .width('100%')
          .padding(12)
          .backgroundColor(this.optBgColor(idx))
          .borderRadius(10)
          .border({ width: 1, color: this.optBorderColor(idx) })
          .onClick(() => {
            if (!this.readonly) {
              this.onSelectOption(this.index, idx);
            }
          })
        }, (opt: string, idx: number) => `${this.index}_${idx}_${opt}`)
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .borderRadius(12)
    .shadow({ radius: 6, color: '#0D000000', offsetY: 2 })
  }

  private typeLabel(): string {
    if (this.question.type === 'fill_blank') {
      return '填空题';
    }
    if (this.question.type === 'author_choice') {
      return '作者题';
    }
    return '朝代题';
  }

  private isCorrectOpt(idx: number): boolean {
    return this.showResult && idx === this.correctIndex;
  }

  private isWrongPick(idx: number): boolean {
    return this.showResult && idx === this.selectedIndex && idx !== this.correctIndex;
  }

  private optBgColor(idx: number): string {
    if (this.isCorrectOpt(idx)) {
      return this.darkMode ? '#1B3320' : '#E8F5E9';
    }
    if (this.isWrongPick(idx)) {
      return this.darkMode ? '#3A1F22' : '#FFEBEE';
    }
    if (this.selectedIndex === idx) {
      return this.darkMode ? '#332B4D' : '#F3F0FC';
    }
    return this.darkMode ? '#252525' : '#FFFFFF';
  }

  private optBorderColor(idx: number): string {
    if (this.isCorrectOpt(idx)) {
      return '#4CAF50';
    }
    if (this.isWrongPick(idx)) {
      return '#F44336';
    }
    if (this.selectedIndex === idx) {
      return '#5D4F92';
    }
    return this.darkMode ? '#333333' : '#E5E5E5';
  }

  private optTextColor(idx: number): string {
    if (this.isCorrectOpt(idx)) {
      return this.darkMode ? '#81C784' : '#2E7D32';
    }
    if (this.isWrongPick(idx)) {
      return this.darkMode ? '#EF9A9A' : '#C62828';
    }
    return this.darkMode ? '#DDDDDD' : '#1A1A1A';
  }

  private bulletBgColor(idx: number): string {
    if (this.isCorrectOpt(idx)) {
      return '#4CAF50';
    }
    if (this.isWrongPick(idx)) {
      return '#F44336';
    }
    if (this.selectedIndex === idx) {
      return '#5D4F92';
    }
    return this.darkMode ? '#2A2440' : '#EDE9F8';
  }

  private bulletTextColor(idx: number): string {
    if (this.isCorrectOpt(idx) || this.isWrongPick(idx) || this.selectedIndex === idx) {
      return '#FFFFFF';
    }
    return this.darkMode ? '#B39DDB' : '#5D4F92';
  }
}
