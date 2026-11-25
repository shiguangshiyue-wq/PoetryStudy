import { router } from '@kit.ArkUI';
import { Constant } from '../common/Constant';
import { QuizDataHolder } from '../model/QuizDataHolder';

@Entry
@Component
struct QuizResult {
  @State recordId: number = 0;
  @State score: number = 0;
  @State total: number = 0;
  @State questionCount: number = 0;
  @State wrongIds: number[] = [];
  @State wrongCount: number = 0;
  @State rateValue: number = 0;
  @State gradeText: string = '';
  @State gradeColorValue: string = '#4CAF50';
  @State correctCountValue: number = 0;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  aboutToAppear(): void {
    // 从静态数据类读取预计算好的结果
    this.score = QuizDataHolder.score;
    this.total = QuizDataHolder.total;
    this.questionCount = QuizDataHolder.questionCount;
    this.recordId = QuizDataHolder.recordId;
    this.rateValue = QuizDataHolder.rateValue;
    this.gradeText = QuizDataHolder.gradeText;
    this.gradeColorValue = QuizDataHolder.gradeColor;
    this.correctCountValue = QuizDataHolder.correctCount;

    const idsStr: string = QuizDataHolder.wrongIdsStr;
    if (idsStr.length > 0) {
      this.wrongIds = idsStr.split(',').map((s: string) => Number(s));
    }
    this.wrongCount = this.wrongIds.length;
  }

  build() {
    Column({ space: 0 }) {
      Row({ space: 12 }) {
        Text('‹')
          .fontSize(22)
          .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            router.back();
          })
        Text('测验结果')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      Scroll() {
        Column({ space: 20 }) {
          // 分数卡片
          Column({ space: 10 }) {
            Text(this.rateValue.toString())
              .fontSize(64)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.gradeColorValue)
            Text('分')
              .fontSize(14)
              .fontColor('#999999')
            Text(this.score.toString() + ' / ' + this.total.toString())
              .fontSize(15)
              .fontColor(this.darkMode ? '#CCCCCC' : '#666666')
            Text(this.gradeText)
              .fontSize(17)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.gradeColorValue)
              .margin({ top: 6 })
          }
          .width('100%')
          .padding({ top: 40, bottom: 34 })
          .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
          .borderRadius(16)
          .shadow({ radius: 10, color: '#14000000', offsetY: 3 })

          // 统计行
          Row({ space: 12 }) {
            this.SummaryCell('答对', this.correctCountValue.toString(), '#4CAF50')
            this.SummaryCell('答错', this.wrongCount.toString(), '#F44336')
            this.SummaryCell('总题数', (this.questionCount > 0 ? this.questionCount : Math.round(this.total / Constant.QUIZ_SCORE_PER_QUESTION)).toString(), '#5D4F92')
          }
          .width('100%')

          // 错题提示
          if (this.wrongCount > 0) {
            Column({ space: 12 }) {
              Text(`有 ${this.wrongCount} 道错题已自动加入错题本`)
                .fontSize(14)
                .fontColor(this.darkMode ? '#FFB74D' : '#FF9800')
                .width('100%')
                .textAlign(TextAlign.Center)
                .padding(12)
                .backgroundColor(this.darkMode ? '#3A2F1E' : '#FFF8E1')
                .borderRadius(10)
              Button('去错题本复习')
                .fontSize(15)
                .height(44)
                .width('100%')
                .backgroundColor('#5D4F92')
                .borderRadius(8)
                .onClick(() => {
                  router.pushUrl({ url: Constant.ROUTE_WRONG_BOOK });
                })
            }
            .width('100%')
          } else if (this.questionCount > 0 || this.total > 0) {
            Text('全部答对，太棒了！')
              .fontSize(14)
              .fontColor(this.darkMode ? '#81C784' : '#4CAF50')
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding(12)
              .backgroundColor(this.darkMode ? '#1B3320' : '#E8F5E9')
              .borderRadius(10)
          }

          // 操作按钮
          Row({ space: 12 }) {
            Button('返回测验')
              .fontSize(15)
              .height(46)
              .backgroundColor(this.darkMode ? '#333333' : '#EEEEEE')
              .fontColor(this.darkMode ? '#CCCCCC' : '#666666')
              .layoutWeight(1)
              .borderRadius(8)
              .onClick(() => {
                router.pushUrl({ url: Constant.ROUTE_QUIZ_PAGE });
              })
            Button('测验记录')
              .fontSize(15)
              .height(46)
              .backgroundColor('#5D4F92')
              .layoutWeight(1)
              .borderRadius(8)
              .onClick(() => {
                router.pushUrl({ url: Constant.ROUTE_QUIZ_RECORD });
              })
          }
          .width('100%')

          Button('回到首页')
            .fontSize(15)
            .height(48)
            .width('100%')
            .backgroundColor('#4CAF50')
            .borderRadius(8)
            .onClick(() => {
              router.pushUrl({ url: Constant.ROUTE_INDEX });
            })
        }
        .width('100%')
        .padding(16)
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.darkMode ? '#121212' : '#F5F5F5')
  }

  @Builder
  SummaryCell(label: string, value: string, color: string) {
    Column({ space: 6 }) {
      Text(value)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
      Text(label)
        .fontSize(13)
        .fontColor('#999999')
    }
    .layoutWeight(1)
    .padding({ top: 18, bottom: 18 })
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .borderRadius(12)
    .alignItems(HorizontalAlign.Center)
  }
}