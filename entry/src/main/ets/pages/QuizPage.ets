import { QuizQuestion, QuizModel } from '../model/QuizModel';
import { PoemModel } from '../model/PoemModel';
import { WrongModel } from '../model/WrongModel';
import { WrongQuestion } from '../entity/WrongQuestion';
import { Poem } from '../entity/Poem';
import { Constant } from '../common/Constant';
import { QuizItem } from '../components/QuizItem';
import { PageHeader } from '../components/PageHeader';
import { ToastUtil } from '../common/ToastUtil';
import { EmptyView } from '../components/EmptyView';
import { QuizDataHolder } from '../model/QuizDataHolder';
import { router } from '@kit.ArkUI';
import { Logger } from '../common/Logger';
import { ErrorHandler } from '../common/ErrorHandler';
import { Theme } from '../common/Theme';

const TAG: string = 'QuizPage';

@Entry
@Component
struct QuizPage {
  @State questions: QuizQuestion[] = [];
  @State answers: number[] = [];
  @State generating: boolean = true;
  @State submitted: boolean = false;
  @State showConfirmDialog: boolean = false;
  @State remainingSeconds: number = Constant.QUIZ_TIME_LIMIT_SECOND;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;
  private timerId: number = -1;
  private destroyed: boolean = false;

  async aboutToAppear(): Promise<void> {
    await this.generateQuiz();
  }

  private startTimer(reset: boolean = true): void {
    this.stopTimer();
    if (reset) {
      this.remainingSeconds = Constant.QUIZ_TIME_LIMIT_SECOND;
    }
    this.timerId = setInterval(() => {
      if (this.destroyed) {
        this.stopTimer();
        return;
      }
      if (this.submitted) {
        this.stopTimer();
        return;
      }
      if (this.remainingSeconds <= 1) {
        this.remainingSeconds = 0;
        this.stopTimer();
        this.showConfirmDialog = false;
        ToastUtil.show('答题时间到，自动交卷', 2000);
        this.doSubmit();
      } else {
        this.remainingSeconds = this.remainingSeconds - 1;
      }
    }, 1000);
  }

  private stopTimer(): void {
    if (this.timerId >= 0) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  private formatRemaining(): string {
    const m: number = Math.floor(this.remainingSeconds / 60);
    const s: number = this.remainingSeconds % 60;
    const mm: string = m < 10 ? `0${m}` : `${m}`;
    const ss: string = s < 10 ? `0${s}` : `${s}`;
    return `${mm}:${ss}`;
  }

  async generateQuiz(): Promise<void> {
    this.stopTimer();
    this.generating = true;
    this.questions = [];
    this.answers = [];
    this.submitted = false;
    try {
      const poems: Poem[] = await PoemModel.randomPoems(Constant.QUIZ_QUESTION_COUNT);
      if (poems.length === 0) {
        this.generating = false;
        return;
      }
      const dynasties: string[] = await PoemModel.getDynasties();
      const authors: string[] = await PoemModel.getAuthors();
      // 页面已销毁则丢弃本次生成，避免在已销毁组件上启动定时器
      if (this.destroyed) {
        return;
      }
      const qs: QuizQuestion[] = [];
      const ans: number[] = [];
      const types: string[] = [Constant.QUESTION_TYPE_FILL, Constant.QUESTION_TYPE_AUTHOR, Constant.QUESTION_TYPE_DYNASTY];
      for (let i = 0; i < poems.length; i++) {
        const p: Poem = poems[i];
        const type: string = types[i % types.length];
        let q: QuizQuestion | null = null;
        if (type === Constant.QUESTION_TYPE_FILL) {
          q = QuizModel.buildFillBlankQuestion(p);
        } else if (type === Constant.QUESTION_TYPE_AUTHOR) {
          q = QuizModel.buildAuthorQuestion(p);
        } else {
          q = QuizModel.buildDynastyQuestion(p);
        }
        if (q !== null) {
          q.id = QuizModel.newQuestionId();
          q.options = this.buildOptions(q, p, poems, dynasties, authors);
          qs.push(q);
          ans.push(-1);
        }
      }
      this.questions = qs;
      this.answers = ans;
      if (qs.length > 0) {
        this.startTimer();
      }
      Logger.info(TAG, `generated ${qs.length} questions`);
    } catch (e) {
      ErrorHandler.handle(TAG, 'generate', e, '生成题目失败，请重试');
    }
    this.generating = false;
  }

  private buildOptions(q: QuizQuestion, poem: Poem, poems: Poem[], dynasties: string[], authors: string[]): string[] {
    const correct: string = q.correctAnswer;
    const pool: Set<string> = new Set<string>();
    pool.add(correct);
    if (q.type === Constant.QUESTION_TYPE_AUTHOR) {
      for (const a of authors) {
        if (a !== correct) {
          pool.add(a);
        }
        if (pool.size >= 4) {
          break;
        }
      }
    } else if (q.type === Constant.QUESTION_TYPE_DYNASTY) {
      for (const d of dynasties) {
        if (d !== correct) {
          pool.add(d);
        }
        if (pool.size >= 4) {
          break;
        }
      }
    } else {
      const lines: string[] = poem.content.split('\n').join('，').split(/[，。！？、\s]+/)
        .filter((s: string) => s.trim().length >= 2 && s !== correct);
      for (const seg of lines) {
        pool.add(seg);
        if (pool.size >= 4) {
          break;
        }
      }
      for (const p of poems) {
        if (pool.size >= 4) {
          break;
        }
        const segs: string[] = p.content.split('\n').join('，').split(/[，。！？、\s]+/)
          .filter((s: string) => s.trim().length >= 2 && s !== correct);
        for (const s of segs) {
          pool.add(s);
          if (pool.size >= 4) {
            break;
          }
        }
      }
    }
    const arr: string[] = Array.from(pool).slice(0, 4);
    for (let i = arr.length - 1; i > 0; i--) {
      const j: number = Math.floor(Math.random() * (i + 1));
      const tmp: string = arr[i];
      arr[i] = arr[j];
      arr[j] = tmp;
    }
    return arr;
  }

  aboutToDisappear(): void {
    this.destroyed = true;
    this.stopTimer();
  }

  onSelectOption(qIdx: number, optIdx: number): void {
    if (this.submitted) {
      return;
    }
    const next: number[] = this.answers.slice();
    next[qIdx] = optIdx;
    this.answers = next;
  }

  answeredCount(): number {
    let c: number = 0;
    for (const a of this.answers) {
      if (a >= 0) {
        c++;
      }
    }
    return c;
  }

  submitQuiz(): void {
    const unanswered: number = this.answers.filter((a: number) => a < 0).length;
    if (unanswered > 0) {
      ToastUtil.show(`还有 ${unanswered} 题未作答，请先完成`, 2000);
      return;
    }
    this.showConfirmDialog = true;
  }

  async doSubmit(): Promise<void> {
    if (this.submitted) {
      return;
    }
    this.stopTimer();
    this.showConfirmDialog = false;
    this.submitted = true;
    let score: number = 0;
    const wrongList: WrongQuestion[] = [];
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
        wrongList.push(w);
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
      this.submitted = false;
      // 恢复剩余倒计时，避免保存失败后失去限时保护
      if (this.remainingSeconds > 0 && !this.destroyed) {
        this.startTimer(false);
      }
      return;
    }
    if (this.destroyed) {
      return;
    }
    // 记录落库成功后再写错题，失败也不会留下"没有记录的孤儿错题"，重试也不会重复
    const wrongIds: number[] = [];
    try {
      for (const w of wrongList) {
        const rowId: number = await WrongModel.add(w);
        if (rowId > 0) {
          wrongIds.push(rowId);
        }
      }
    } catch (e) {
      ErrorHandler.handle(TAG, 'save wrong questions', e, '错题写入失败，可在错题本重练');
    }
    if (this.destroyed) {
      return;
    }
    // 预计算所有结果值
    const qc: number = this.questions.length;
    const rateVal: number = total > 0 ? Math.round(score * 100 / total) : 0;
    const gradeTxt: string = QuizDataHolder.gradeTextOf(rateVal);
    const gradeClr: string = QuizDataHolder.gradeColorOf(rateVal);
    const correctCnt: number = qc - wrongList.length;
    // 通过静态数据类传递结果
    QuizDataHolder.score = score;
    QuizDataHolder.total = total;
    QuizDataHolder.questionCount = qc;
    QuizDataHolder.recordId = recordId;
    QuizDataHolder.wrongIdsStr = wrongIds.join(',');
    QuizDataHolder.rateValue = rateVal;
    QuizDataHolder.gradeText = gradeTxt;
    QuizDataHolder.gradeColor = gradeClr;
    QuizDataHolder.correctCount = correctCnt;
    router.replaceUrl({ url: Constant.ROUTE_QUIZ_RESULT });
  }

  build() {
    Stack() {
      Column({ space: 0 }) {
        PageHeader({
          title: $r('app.string.page_quiz'),
          rightText: $r('app.string.action_retry_quiz'),
          hasRight: true,
          rightFontSize: 13,
          bottomPadding: 8,
          onRight: () => {
            if (this.submitted) {
              return;
            }
            this.generateQuiz();
          }
        })

        if (this.generating) {
          Column({ space: 14 }) {
            LoadingProgress()
              .width(40)
              .height(40)
              .color('#5D4F92')
            Text('正在生成题目...')
              .fontSize(14)
              .fontColor('#999999')
          }
          .width('100%')
          .padding({ top: 80 })
        } else if (this.questions.length === 0) {
          EmptyView({
            title: '题库为空',
            subtitle: '请先浏览诗词后再来测验',
            icon: '📝'
          })
        } else {
          Scroll() {
            Column({ space: 0 }) {
              Row({ space: 8 }) {
                Text(`共${this.questions.length} 题`)
                  .fontSize(13)
                  .fontColor(this.darkMode ? '#CCCCCC' : '#666666')
                  .layoutWeight(1)
                Text(this.formatRemaining())
                  .fontSize(13)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.remainingSeconds <= 60 ? '#F44336' : this.darkMode ? '#B39DDB' : '#5D4F92')
                Text(`已答 ${this.answeredCount()} / ${this.questions.length}`)
                  .fontSize(13)
                  .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
              }
              .width('100%')
              .padding({ left: 15, right: 20, top: 6, bottom: 10 })

              Column({ space: 10 }) {
                ForEach(this.questions, (q: QuizQuestion, idx: number) => {
                  QuizItem({
                    question: q,
                    selectedIndex: this.answers[idx],
                    index: idx,
                    total: this.questions.length,
                    onSelectOption: (qi: number, oi: number) => {
                      this.onSelectOption(qi, oi);
                    }
                  })
                }, (q: QuizQuestion, idx: number) => `q_${idx}_${q.id}`)
              }
              .width('100%')
              .padding({ left: 19, right: 23, bottom: 25 })

              Row() {
                Button('交卷')
                  .fontSize(17)
                  .height(48)
                  .width('100%')
                  .backgroundColor('#4CAF50')
                  .borderRadius(10)
                  .onClick(() => {
                    this.submitQuiz();
                  })
              }
              .width('100%')
              .padding({ left: 23, right: 27, top: 30, bottom: 28 })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
          }
          .layoutWeight(1)
          .width('100%')
          .scrollBar(BarState.Auto)
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor(Theme.pageBg(this.darkMode))

      // 确认交卷弹窗
      if (this.showConfirmDialog) {
        Column() {
          Column({ space: 24 }) {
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
                .fontSize(16)
                .height(42)
                .backgroundColor(this.darkMode ? '#2A2A2A' : '#EEEEEE')
                .fontColor(this.darkMode ? '#CCCCCC' : '#666666')
                .layoutWeight(1)
                .borderRadius(8)
                .onClick(() => {
                  this.showConfirmDialog = false;
                })
              Button('确认交卷')
                .fontSize(13)
                .height(38)
                .backgroundColor('#4CAF50')
                .fontColor(this.darkMode ? '#1E1E1E' : Color.White)
                .layoutWeight(1)
                .borderRadius(10)
                .onClick(async () => {
                  this.showConfirmDialog = false;
                  await this.doSubmit();
                })
            }
            .width('100%')
          }
          .width('80%')
          .padding(26)
          .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
          .borderRadius(18)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#66000000')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          this.showConfirmDialog = false;
        })
      }
    }
    .width('100%')
    .height('100%')
    
  }
}
