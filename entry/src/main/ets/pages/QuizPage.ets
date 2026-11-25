import { QuizQuestion, QuizModel } from '../model/QuizModel';
import { PoemModel } from '../model/PoemModel';
import { WrongModel } from '../model/WrongModel';
import { WrongQuestion } from '../entity/WrongQuestion';
import { Poem } from '../entity/Poem';
import { Constant } from '../common/Constant';
import { QuizItem } from '../components/QuizItem';
import { ToastUtil } from '../common/ToastUtil';
import { EmptyView } from '../components/EmptyView';
import { QuizDataHolder } from '../model/QuizDataHolder';
import { router } from '@kit.ArkUI';
import { Logger } from '../common/Logger';

const TAG: string = 'QuizPage';

@Entry
@Component
struct QuizPage {
  @State questions: QuizQuestion[] = [];
  @State answers: number[] = [];
  @State generating: boolean = true;
  @State submitted: boolean = false;
  @State showConfirmDialog: boolean = false;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  async aboutToAppear(): Promise<void> {
    await this.generateQuiz();
  }

  async generateQuiz(): Promise<void> {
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
          q.options = this.buildOptions(q, p, poems, dynasties);
          qs.push(q);
          ans.push(-1);
        }
      }
      this.questions = qs;
      this.answers = ans;
      Logger.info(TAG, `generated ${qs.length} questions`);
    } catch (e) {
      Logger.error(TAG, `generate failed: ${JSON.stringify(e)}`);
    }
    this.generating = false;
  }

  private buildOptions(q: QuizQuestion, poem: Poem, poems: Poem[], dynasties: string[]): string[] {
    const correct: string = q.correctAnswer;
    const pool: Set<string> = new Set<string>();
    pool.add(correct);
    if (q.type === Constant.QUESTION_TYPE_AUTHOR) {
      for (const p of poems) {
        if (p.author !== correct && p.dynasty === poem.dynasty) {
          pool.add(p.author);
        }
      }
      for (const p of poems) {
        if (pool.size >= 4) {
          break;
        }
        if (p.author !== correct) {
          pool.add(p.author);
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
    while (pool.size < 4) {
      pool.add(`干扰项${pool.size}`);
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
    this.submitted = true;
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
    const recordId: number = await QuizModel.saveRecord(score, total, questionsJson, answersJson);
    // 预计算所有结果值
    const qc: number = this.questions.length;
    const rateVal: number = total > 0 ? Math.round(score * 100 / total) : 0;
    let gradeTxt: string = '';
    let gradeClr: string = '#4CAF50';
    if (rateVal >= 90) {
      gradeTxt = '优秀 🎉';
      gradeClr = '#4CAF50';
    } else if (rateVal >= 80) {
      gradeTxt = '良好 👍';
      gradeClr = '#4CAF50';
    } else if (rateVal >= 60) {
      gradeTxt = '及格 💪';
      gradeClr = '#FF9800';
    } else {
      gradeTxt = '继续加油 📚';
      gradeClr = '#F44336';
    }
    const correctCnt: number = qc - wrongIds.length;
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
          Text('诗词测验')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
            .layoutWeight(1)
          Text('重新出题')
            .fontSize(13)
            .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
            .onClick(() => {
              this.generateQuiz();
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .padding({ left: 16, right: 16, top: 12, bottom: 8 })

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
      .backgroundColor(this.darkMode ? '#121212' : '#F5F5F5')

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
