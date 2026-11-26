import { router } from '@kit.ArkUI';
import { Constant } from '../common/Constant';
import { DateUtil } from '../common/DateUtil';
import { QuizQuestion } from '../model/QuizModel';
import { QuizModel } from '../model/QuizModel';
import { QuizDataHolder } from '../model/QuizDataHolder';
import { WrongModel } from '../model/WrongModel';
import { WrongQuestion } from '../entity/WrongQuestion';
import { QuizItem } from '../components/QuizItem';
import { PageHeader } from '../components/PageHeader';
import { ToastUtil } from '../common/ToastUtil';
import { ErrorHandler } from '../common/ErrorHandler';
import { Theme } from '../common/Theme';
import { Logger } from '../common/Logger';

const TAG: string = 'QuizReview';

@Entry
@Component
struct QuizReview {
  @State questions: QuizQuestion[] = [];
  @State answers: number[] = [];
  @State showConfirmDialog: boolean = false;
  @State readonly: boolean = false;
  @State recordScore: number = 0;
  @State recordTotal: number = 0;
  @State recordTime: number = 0;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  async aboutToAppear(): Promise<void> {
    const params = router.getParams() as Record<string, Object> | undefined;
    if (params !== undefined && params !== null) {
      const qJson = params['questionsJson'] as string;
      const aJson = params['answersJson'] as string;
      if (qJson) {
        this.questions = JSON.parse(qJson);
      }
      if (aJson) {
        this.answers = JSON.parse(aJson);
      }
      const ro = params['readonly'] as boolean;
      if (ro !== undefined && ro !== null) {
        this.readonly = ro;
      }
      const sc = params['score'] as number;
      const tt = params['total'] as number;
      const ct = params['createdAt'] as number;
      this.recordScore = sc !== undefined && sc !== null ? Number(sc) : 0;
      this.recordTotal = tt !== undefined && tt !== null ? Number(tt) : 0;
      this.recordTime = ct !== undefined && ct !== null ? Number(ct) : 0;
    }
  }

  build() {
    Column({ space: 0 }) {
      PageHeader({
        title: this.readonly ? $r('app.string.page_quiz_review_readonly') : $r('app.string.page_quiz_review'),
        rightText: `${this.questions.length} 题`,
        hasRight: true,
        rightFontSize: 13,
        rightColor: '#999999',
        bottomPadding: 8
      })

      if (this.readonly) {
        Row({ space: 16 }) {
          Text(`得分 ${this.recordScore} / ${this.recordTotal}`)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.recordTotal > 0 ? QuizDataHolder.gradeColorOf(Math.round(this.recordScore * 100 / this.recordTotal)) : '#F44336')
          Text(this.recordTime > 0 ? DateUtil.formatDateTime(this.recordTime) : '')
            .fontSize(12)
            .fontColor('#999999')
            .layoutWeight(1)
            .textAlign(TextAlign.End)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 10, bottom: 10 })
        .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
        .borderRadius(10)
        .margin({ left: 16, right: 16, bottom: 4 })
      }

      Scroll() {
        Column({ space: 14 }) {
          ForEach(this.questions, (q: QuizQuestion, idx: number) => {
            QuizItem({
              question: q,
              selectedIndex: idx < this.answers.length ? this.answers[idx] : -1,
              index: idx,
              total: this.questions.length,
              readonly: this.readonly,
              showResult: this.readonly,
              correctIndex: this.readonly ? this.correctIndexOf(q) : -1,
              onSelectOption: (qi: number, oi: number) => {
                this.selectOption(qi, oi);
              }
            })
          }, (q: QuizQuestion, idx: number) => `review_${idx}_${q.id}`)
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 8 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Auto)

      if (!this.readonly) {
        Row() {
          Button('确认交卷')
            .fontSize(15)
            .height(46)
            .width('100%')
            .backgroundColor('#4CAF50')
            .onClick(() => {
              this.showConfirmDialog = true;
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 20 })
      }

      // 确认交卷弹窗
      if (this.showConfirmDialog && !this.readonly) {
        Column() {
          Column({ space: 20 }) {
            Text('确认交卷')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')

            Text('是否确认交卷？')
              .fontSize(15)
              .fontColor(this.darkMode ? '#CCCCCC' : '#666666')
              .textAlign(TextAlign.Center)
              .width('100%')

            Row({ space: 16 }) {
              Button('取消')
                .fontSize(15)
                .height(40)
                .backgroundColor(this.darkMode ? '#333333' : '#EEEEEE')
                .fontColor(this.darkMode ? '#CCCCCC' : '#666666')
                .layoutWeight(1)
                .onClick(() => {
                  this.showConfirmDialog = false;
                })
              Button('确认交卷')
                .fontSize(15)
                .height(40)
                .backgroundColor('#4CAF50')
                .fontColor(Color.White)
                .layoutWeight(1)
                .onClick(() => {
                  this.showConfirmDialog = false;
                  this.doSubmit();
                })
            }
            .width('100%')
          }
          .width('85%')
          .padding(24)
          .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
          .borderRadius(16)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#66000000')
        .position({ x: 0, y: 0 })
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          this.showConfirmDialog = false;
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.pageBg(this.darkMode))
  }

  // 非只读模式下可改选答案（只读模式下 QuizItem 不会回调到这里）
  private selectOption(qIdx: number, optIdx: number): void {
    if (this.readonly) {
      return;
    }
    const next: number[] = this.answers.slice();
    next[qIdx] = optIdx;
    this.answers = next;
  }

  private correctIndexOf(q: QuizQuestion): number {
    for (let i = 0; i < q.options.length; i++) {
      if (q.options[i] === q.correctAnswer) {
        return i;
      }
    }
    return -1;
  }

  async doSubmit(): Promise<void> {
    let score: number = 0;
    const wrongIds: number[] = [];
    for (let i = 0; i < this.questions.length; i++) {
      const q: QuizQuestion = this.questions[i];
      const optIdx: number = this.answers[i];
      const userAnswer: string = optIdx >= 0 && optIdx < q.options.length ? q.options[optIdx] : '';
      q.userAnswer = userAnswer;
      q.correct = userAnswer === q.correctAnswer;
      if (q.correct) {
        score = score + Constant.QUIZ_SCORE_PER_QUESTION;
      } else {
        const w: WrongQuestion = new WrongQuestion();
        w.poemId = q.poemId;
        w.questionType = q.type;
        w.question = q.question;
        w.userAnswer = userAnswer;
        w.correctAnswer = q.correctAnswer;
        w.mastered = false;
        w.createdAt = Date.now();
        const rowId: number = await WrongModel.add(w);
        if (rowId > 0) {
          wrongIds.push(rowId);
        }
      }
    }
    const total: number = this.questions.length * Constant.QUIZ_SCORE_PER_QUESTION;
    const questionsJson: string = JSON.stringify(this.questions);
    const answersJson: string = JSON.stringify(this.answers);
    let recordId: number = 0;
    try {
      recordId = await QuizModel.saveRecord(score, total, questionsJson, answersJson);
    } catch (e) {
      ErrorHandler.handle(TAG, 'save record', e, '保存测验记录失败，请重试');
      return;
    }
    const params: Record<string, Object> = {};
    params[Constant.PARAM_RECORD_ID] = recordId;
    params['score'] = score;
    params['total'] = total;
    params['questionCount'] = this.questions.length;
    params[Constant.PARAM_WRONG_IDS] = wrongIds.join(',');
    router.replaceUrl({ url: Constant.ROUTE_QUIZ_RESULT, params: params });
  }
}