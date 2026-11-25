import { router, LengthMetrics } from '@kit.ArkUI';
import { CheckInStats } from '../entity/CheckIn';
import { CheckInModel } from '../model/CheckInModel';
import { PoemModel } from '../model/PoemModel';
import { Poem } from '../entity/Poem';
import { Constant } from '../common/Constant';
import { DateUtil } from '../common/DateUtil';
import { CalendarCard } from '../components/CalendarCard';
import { ToastUtil } from '../common/ToastUtil';
import { EmptyView } from '../components/EmptyView';
import { Logger } from '../common/Logger';

const TAG: string = 'CheckInPage';

interface QuizQuestion {
  question: string;
  options: string[];
  correctIndex: number;
}

@Entry
@Component
struct CheckInPage {
  @State todayPoem: Poem | null = null;
  @State checkedDates: string[] = [];
  @State todayChecked: boolean = false;
  @State stats: CheckInStats = new CheckInStats();
  @State selectedDate: string = DateUtil.today();
  @State currentYear: number = new Date().getFullYear();
  @State currentMonth: number = new Date().getMonth() + 1;
  @State loading: boolean = true
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  // 答题状态
  @State showQuiz: boolean = false;
  @State questions: QuizQuestion[] = [];
  @State currentQIndex: number = 0;
  @State selectedAnswers: number[] = [];
  @State quizSubmitted: boolean = false;
  @State quizPassed: boolean = false;
  @State correctCount: number = 0;

  async aboutToAppear(): Promise<void> {
    const params = router.getParams() as Record<string, Object> | undefined;
    if (params !== undefined && params !== null) {
      const d = params[Constant.PARAM_DATE] as string;
      if (d !== undefined && d !== null && d.length > 0) {
        this.selectedDate = d;
        const parts: string[] = d.split('-');
        if (parts.length === 3) {
          this.currentYear = Number(parts[0]);
          this.currentMonth = Number(parts[1]);
        }
      }
    }
    await this.load();
  }

  async load(): Promise<void> {
    this.loading = true;
    try {
      this.todayPoem = await PoemModel.getTodayPoem();
      this.todayChecked = await CheckInModel.isCheckedIn();
      this.checkedDates = await CheckInModel.listAllDates();
      this.stats = await CheckInModel.getStats(this.currentYear, this.currentMonth);
    } catch (e) {
      Logger.error(TAG, `load failed: ${JSON.stringify(e)}`);
    }
    this.loading = false;
  }

  getCurrentQuestion(): QuizQuestion {
    return this.questions[this.currentQIndex];
  }

  isQuestionCorrect(idx: number): boolean {
    return this.selectedAnswers[idx] === this.questions[idx].correctIndex;
  }

  startQuiz(): void {
    if (this.todayPoem === null || this.todayChecked) {
      return;
    }
    this.questions = this.generateQuestions(this.todayPoem);
    this.currentQIndex = 0;
    this.selectedAnswers = [];
    this.quizSubmitted = false;
    this.quizPassed = false;
    this.correctCount = 0;
    this.showQuiz = true;
  }

  generateQuestions(poem: Poem): QuizQuestion[] {
    const qs: QuizQuestion[] = [];
    const lines: string[] = poem.content.split('\n').filter(l => l.trim().length > 0);

    // 题目1：朝代题
    const dynasties: string[] = ['唐代', '宋代', '元代', '明代', '清代', '汉代', '先秦', '南北朝'];
    let dynastyOptions: string[] = [poem.dynasty];
    const otherDynasties: string[] = dynasties.filter(d => d !== poem.dynasty);
    while (dynastyOptions.length < 4 && otherDynasties.length > 0) {
      const idx: number = Math.floor(Math.random() * otherDynasties.length);
      const opt: string = otherDynasties.splice(idx, 1)[0];
      if (!dynastyOptions.includes(opt)) {
        dynastyOptions.push(opt);
      }
    }
    dynastyOptions = this.shuffleArray(dynastyOptions);
    qs.push({
      question: `《${poem.title}》是哪个朝代的诗？`,
      options: dynastyOptions,
      correctIndex: dynastyOptions.indexOf(poem.dynasty)
    });

    // 题目2：作者题
    const authors: string[] = ['李白', '杜甫', '白居易', '王维', '苏轼', '李清照', '辛弃疾', '杜牧', '李商隐', '王之涣', '王昌龄', '刘禹锡', '陶渊明', '陆游'];
    let authorOptions: string[] = [poem.author];
    const otherAuthors: string[] = authors.filter(a => a !== poem.author);
    while (authorOptions.length < 4 && otherAuthors.length > 0) {
      const idx: number = Math.floor(Math.random() * otherAuthors.length);
      const opt: string = otherAuthors.splice(idx, 1)[0];
      if (!authorOptions.includes(opt)) {
        authorOptions.push(opt);
      }
    }
    authorOptions = this.shuffleArray(authorOptions);
    qs.push({
      question: `《${poem.title}》的作者是谁？`,
      options: authorOptions,
      correctIndex: authorOptions.indexOf(poem.author)
    });

    // 题目3：填空题 - 从诗中挖空
    if (lines.length >= 2) {
      const pickIdx: number = Math.floor(Math.random() * lines.length);
      const pickedLine: string = lines[pickIdx];
      const chars: string[] = pickedLine.split('');
      if (chars.length >= 2) {
        const blankStart: number = Math.floor(chars.length / 3);
        const blankLen: number = Math.min(2, Math.max(1, Math.floor(chars.length / 4)));
        const answerChars: string[] = chars.slice(blankStart, blankStart + blankLen);
        const displayChars: string[] = [...chars];
        for (let i = blankStart; i < blankStart + blankLen && i < displayChars.length; i++) {
          displayChars[i] = '＿';
        }
        const displayLine: string = displayChars.join('');
        const correctAnswer: string = answerChars.join('');
        const distractors: string[] = [];
        const allPossible: string[] = ['春', '秋', '风', '月', '花', '雪', '山', '水', '云', '日', '夜', '天', '人', '心', '梦', '雨', '江', '海', '鸟', '林'];
        const used: string[] = [correctAnswer];
        while (distractors.length < 3) {
          const rand: string = allPossible[Math.floor(Math.random() * allPossible.length)];
          if (!used.includes(rand)) {
            distractors.push(rand);
            used.push(rand);
          }
        }
        let fillOptions: string[] = [correctAnswer, ...distractors];
        fillOptions = this.shuffleArray(fillOptions);
        qs.push({
          question: `请补全诗句：\n「${displayLine}」\n括号处应填什么？`,
          options: fillOptions,
          correctIndex: fillOptions.indexOf(correctAnswer)
        });
      }
    }

    // 题目4：内容理解题
    if (lines.length >= 2) {
      const pickIdx: number = Math.floor(Math.random() * lines.length);
      const pickedLine: string = lines[pickIdx];
      let contentOptions: string[] = [pickedLine];
      const pool: string[] = [
        '床前明月光', '疑是地上霜', '举头望明月', '低头思故乡',
        '白日依山尽', '黄河入海流', '欲穷千里目', '更上一层楼',
        '春眠不觉晓', '处处闻啼鸟', '夜来风雨声', '花落知多少',
        '千山鸟飞绝', '万径人踪灭', '孤舟蓑笠翁', '独钓寒江雪',
        '日照香炉生紫烟', '遥看瀑布挂前川', '飞流直下三千尺', '疑是银河落九天'
      ];
      const shuffledPool: string[] = this.shuffleArray(pool.filter(l => l !== pickedLine));
      for (const w of shuffledPool) {
        if (contentOptions.length >= 4) break;
        if (!contentOptions.includes(w)) {
          contentOptions.push(w);
        }
      }
      contentOptions = this.shuffleArray(contentOptions);
      qs.push({
        question: `以下哪句出自《${poem.title}》？`,
        options: contentOptions,
        correctIndex: contentOptions.indexOf(pickedLine)
      });
    }
    return qs.slice(0, 4);
  }

  shuffleArray<T>(arr: T[]): T[] {
    const out: T[] = [...arr];
    for (let i = out.length - 1; i > 0; i--) {
      const j: number = Math.floor(Math.random() * (i + 1));
      const tmp: T = out[i];
      out[i] = out[j];
      out[j] = tmp;
    }
    return out;
  }

  selectAnswer(qIndex: number, optIndex: number): void {
    if (this.quizSubmitted) return;
    this.selectedAnswers[qIndex] = optIndex;
  }

  submitQuiz(): void {
    if (this.selectedAnswers.length < this.questions.length) {
      ToastUtil.show('请完成所有题目', 1500);
      return;
    }
    let correct: number = 0;
    for (let i = 0; i < this.questions.length; i++) {
      if (this.selectedAnswers[i] === this.questions[i].correctIndex) {
        correct++;
      }
    }
    this.correctCount = correct;
    this.quizSubmitted = true;
    this.quizPassed = (correct === this.questions.length);
  }

  async confirmAndCheckIn(): Promise<void> {
    if (this.todayPoem === null) return;
    let ok: boolean = false;
    try {
      ok = await CheckInModel.checkIn(this.todayPoem.id);
    } catch (e) {
      Logger.error(TAG, `checkIn insert failed: ${JSON.stringify(e)}`);
    }
    if (ok) {
      ToastUtil.show('打卡成功 ✓', 1500);
    } else {
      ToastUtil.show('今天已经打过卡了', 1500);
    }
    this.showQuiz = false;
    await this.load();
  }

  async doCheckIn(): Promise<void> {
    if (this.todayPoem === null) return;
    if (this.todayChecked) {
      ToastUtil.show('今日已打卡，无需重复', 1500);
      return;
    }
    this.startQuiz();
  }

  async onDayClick(dateStr: string): Promise<void> {
    const poemId: number = await CheckInModel.getCheckInPoemId(dateStr);
    if (poemId > 0) {
      const params: Record<string, number | string> = {};
      params[Constant.PARAM_POEM_ID] = poemId;
      params[Constant.PARAM_FROM] = Constant.ROUTE_CHECK_IN;
      router.pushUrl({ url: Constant.ROUTE_POEM_DETAIL, params: params });
    } else {
      ToastUtil.show(`${dateStr} 未打卡`, 1200);
    }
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
        Text('背诵打卡')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding({ left: 12, right: 12, top: 12, bottom: 12 })

      if (this.loading) {
        Row() {
          LoadingProgress()
            .width(36)
            .height(36)
            .color('#5D4F92')
        }
        .width('100%')
        .padding({ top: 60 })
      } else {
        Scroll() {
          Column({ space: 16 }) {
            this.StatsBuilder()
            this.TodayBuilder()
            CalendarCard({
              selectedDate: $selectedDate,
              checkedDates: $checkedDates,
              currentYear: $currentYear,
              currentMonth: $currentMonth,
              onDayClick: (d: string) => {
                this.onDayClick(d);
              }
            })
            this.HistoryBuilder()
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 24 })
        }
        .layoutWeight(1)
        .width('100%')
      }

      // 答题弹窗
      if (this.showQuiz) {
        this.QuizOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.darkMode ? '#121212' : '#F5F5F5')
  }

  onPageShow(): void {
    this.load();
  }

  @Builder
  StatsBuilder() {
    Row({ space: 10 }) {
      this.StatCell('总天数', `${this.stats.totalDays}`)
      this.StatCell('连续天数', `${this.stats.consecutiveDays}`)
      this.StatCell('本月', `${this.stats.monthCount}`)
    }
    .width('100%')
  }

  @Builder
  StatCell(label: string, value: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
      Text(label)
        .fontSize(12)
        .fontColor('#999999')
    }
    .layoutWeight(1)
    .padding({ top: 18, bottom: 18 })
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .borderRadius(14)
    .shadow({ radius: 3, color: '#0D000000', offsetY: 1 })
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  TodayBuilder() {
    Column({ space: 12 }) {
      Row() {
        Text('今日诗词')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
        if (this.todayChecked) {
          Text('已打卡 ✓')
            .fontSize(12)
            .fontColor(this.darkMode ? '#1E1E1E' : Color.White)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .backgroundColor('#4CAF50')
            .borderRadius(8)
        }
      }
      .width('100%')

      if (this.todayPoem === null) {
        EmptyView({ title: '暂无诗词数据' })
      } else {
        Column({ space: 10 }) {
          Text(this.todayPoem ? this.todayPoem.title : '')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
            .width('100%')
            .textAlign(TextAlign.Center)
          Text(`${this.todayPoem ? this.todayPoem.dynasty : ''} · ${this.todayPoem ? this.todayPoem.author : ''}`)
            .fontSize(13)
            .fontColor(this.darkMode ? '#CCCCCC' : '#666666')
            .width('100%')
            .textAlign(TextAlign.Center)
          Text((this.todayPoem ? this.todayPoem.content : '').replace(/\n/g, '\n'))
            .fontSize(15)
            .fontColor(this.darkMode ? '#DDDDDD' : '#333333')
            .maxLines(4)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .lineHeight(26)
            .width('100%')
            .textAlign(TextAlign.Center)

          Button(this.todayChecked ? '今日已打卡，明日再来' : '完成今日打卡')
            .fontSize(15)
            .height(46)
            .width('100%')
            .backgroundColor(this.todayChecked ? '#BDBDBD' : '#4CAF50')
            .enabled(!this.todayChecked)
            .onClick(() => {
              this.doCheckIn();
            })
          Button('查看这首诗词详情')
            .fontSize(14)
            .height(40)
            .width('100%')
            .backgroundColor('#5D4F92')
            .onClick(() => {
              if (this.todayPoem === null) {
                return;
              }
              const params: Record<string, number | string> = {};
              params[Constant.PARAM_POEM_ID] = this.todayPoem.id;
              params[Constant.PARAM_FROM] = Constant.ROUTE_CHECK_IN;
              router.pushUrl({ url: Constant.ROUTE_POEM_DETAIL, params: params });
            })
        }
        .width('100%')
        .padding(18)
        .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
        .borderRadius(14)
        .shadow({ radius: 4, color: '#0D000000', offsetY: 2 })
      }
    }
    .width('100%')
  }

  @Builder
  HistoryBuilder() {
    Column({ space: 10 }) {
      Text('打卡记录（点击跳当日诗词）')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
        .width('100%')

      if (this.checkedDates.length === 0) {
        EmptyView({ title: '还没有打卡记录', subtitle: '完成首次打卡后展示', icon: '📅' })
      } else {
        Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(8) } }) {
          ForEach([...this.checkedDates].reverse(), (d: string) => {
            Text(d)
              .fontSize(12)
              .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
              .padding({ left: 12, right: 12, top: 7, bottom: 7 })
              .backgroundColor(this.darkMode ? '#2A2440' : '#EDE9F8')
              .borderRadius(14)
              .onClick(() => {
                this.onDayClick(d);
              })
          }, (d: string) => `hist_${d}`)
        }
        .width('100%')
      }
    }
    .width('100%')
  }

  @Builder
  QuizOverlay() {
    Column() {
      Column({ space: 16 }) {
        Stack() {
          Row() {
            Button('返回')
              .fontSize(14)
              .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
              .height(32)
              .padding({ left: 14, right: 14 })
              .backgroundColor(this.darkMode ? '#2A2440' : '#F0EDF7')
              .borderRadius(16)
              .onClick(() => {
                this.showQuiz = false;
              })
            Blank()
          }
          .width('100%')

          Text('打卡测试')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
        }
        .width('100%')
        .height(40)
        .alignContent(Alignment.Center)

        if (!this.quizSubmitted) {
          // 显示当前题目
          if (this.currentQIndex < this.questions.length) {
            Text(`第 ${this.currentQIndex + 1}/${this.questions.length} 题`)
              .fontSize(14)
              .fontColor('#999999')
              .width('100%')
              .textAlign(TextAlign.Center)

            Text(this.questions[this.currentQIndex].question)
              .fontSize(16)
              .fontColor(this.darkMode ? '#DDDDDD' : '#333333')
              .lineHeight(26)
              .width('100%')
              .padding({ top: 16, bottom: 16 })

            Column({ space: 10 }) {
              ForEach(this.questions[this.currentQIndex].options, (opt: string, idx: number) => {
                Button(opt)
                  .fontSize(15)
                  .height(44)
                  .width('100%')
                  .backgroundColor(
                    this.selectedAnswers[this.currentQIndex] === idx
                      ? '#5D4F92' : this.darkMode ? '#1E1E1E' : Color.White
                  )
                  .fontColor(
                    this.selectedAnswers[this.currentQIndex] === idx
                      ? this.darkMode ? '#1E1E1E' : Color.White : this.darkMode ? '#DDDDDD' : '#333333'
                  )
                  .borderRadius(10)
                  .onClick(() => {
                    this.selectAnswer(this.currentQIndex, idx);
                  })
              }, (opt: string, idx: number) => `opt_${this.currentQIndex}_${idx}`)
            }
            .width('100%')

            Row({ space: 12 }) {
              if (this.currentQIndex > 0) {
                Button('上一题')
                  .fontSize(15)
                  .height(44)
                  .layoutWeight(1)
                  .backgroundColor('#9E9E9E')
                  .borderRadius(10)
                  .onClick(() => {
                    this.currentQIndex--;
                  })
              } else {
                Row().layoutWeight(1)
              }

              if (this.currentQIndex < this.questions.length - 1) {
                Button('下一题')
                  .fontSize(15)
                  .height(44)
                  .layoutWeight(1)
                  .backgroundColor('#5D4F92')
                  .borderRadius(10)
                  .onClick(() => {
                    if (this.selectedAnswers[this.currentQIndex] === undefined) {
                      ToastUtil.show('请先选择答案', 1500);
                      return;
                    }
                    this.currentQIndex++;
                  })
              } else {
                Button('提交答案')
                  .fontSize(15)
                  .height(44)
                  .layoutWeight(1)
                  .backgroundColor('#4CAF50')
                  .borderRadius(10)
                  .onClick(() => {
                    this.submitQuiz();
                  })
              }
            }
            .width('100%')
          }
        } else {
          // 显示结果
          Text(`得分：${this.correctCount}/${this.questions.length}`)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.quizPassed ? '#4CAF50' : '#F44336')
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding({ top: 20 })

          if (this.quizPassed) {
            Text('恭喜全部答对！打卡成功！')
              .fontSize(16)
              .fontColor('#4CAF50')
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 16 })

            Button('确认打卡')
              .fontSize(15)
              .height(44)
              .width('100%')
              .backgroundColor('#4CAF50')
              .borderRadius(10)
              .margin({ top: 20 })
              .onClick(() => {
                this.confirmAndCheckIn();
              })
          } else {
            Text('答错题目，打卡失败。请熟读诗词后再试！')
              .fontSize(16)
              .fontColor('#F44336')
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 20 })

            Scroll() {
              Column({ space: 12 }) {
                ForEach(this.questions, (q: QuizQuestion, idx: number) => {
                  Column({ space: 4 }) {
                    Text(`第 ${idx + 1} 题：${q.question}`)
                      .fontSize(14)
                      .fontColor(this.darkMode ? '#DDDDDD' : '#333333')
                      .lineHeight(22)
                    Text(`你的答案：${this.selectedAnswers[idx] < q.options.length ? q.options[this.selectedAnswers[idx]] : '未作答'}`)
                      .fontSize(13)
                      .fontColor('#F44336')
                    Text(`正确答案：${q.options[q.correctIndex]}`)
                      .fontSize(13)
                      .fontColor('#4CAF50')
                  }
                  .width('100%')
                  .padding(12)
                  .backgroundColor(this.selectedAnswers[idx] !== q.correctIndex ? '#FFF5F5' : '#F0FFF4')
                  .borderRadius(10)
                }, (q: QuizQuestion, idx: number) => `review_${idx}`)
              }
              .width('100%')
            }
            .layoutWeight(1)
            .width('100%')
            .scrollBar(BarState.Off)
            .padding({ top: 16 })

            Row({ space: 12 }) {
              Button('返回诗词详情')
                .fontSize(15)
                .height(44)
                .layoutWeight(1)
                .backgroundColor('#4CAF50')
                .borderRadius(10)
                .onClick(() => {
                  this.showQuiz = false;
                  if (this.todayPoem === null) {
                    return;
                  }
                  const params: Record<string, number | string> = {};
                  params[Constant.PARAM_POEM_ID] = this.todayPoem.id;
                  params[Constant.PARAM_FROM] = Constant.ROUTE_CHECK_IN;
                  router.pushUrl({ url: Constant.ROUTE_POEM_DETAIL, params: params });
                })
              Button('重新测试')
                .fontSize(15)
                .height(44)
                .layoutWeight(1)
                .backgroundColor('#5D4F92')
                .borderRadius(10)
                .onClick(() => {
                  this.startQuiz();
                })
            }
            .width('100%')
            .padding({ top: 16 })
          }
        }
      }
      .width('100%')
      .height('80%')
      .padding(24)
      .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
      .borderRadius(20)
      .shadow({ radius: 8, color: '#33000000', offsetY: 4 })
      .margin({ left: 16, right: 16, top: 80 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#66000000')
    .justifyContent(FlexAlign.Start)
  }
}
