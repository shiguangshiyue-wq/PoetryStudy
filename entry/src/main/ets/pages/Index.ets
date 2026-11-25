import { router } from '@kit.ArkUI';
import { Poem } from '../entity/Poem';
import { PoemModel } from '../model/PoemModel';
import { CollectModel } from '../model/CollectModel';
import { CheckInModel } from '../model/CheckInModel';
import { QuizModel, QuizStats } from '../model/QuizModel';
import { WrongModel } from '../model/WrongModel';
import { NoteModel } from '../model/NoteModel';
import { Constant } from '../common/Constant';
import { EmptyView } from '../components/EmptyView';
import { Logger } from '../common/Logger';

const TAG: string = 'Index';

@Entry
@Component
struct Index {
  // 首页数据
  @State todayPoem: Poem | null = null;
  @State todayChecked: boolean = false;
  @State collected: boolean = false;
  @State loading: boolean = true;

  // 学习数据
  @State checkinDays: number = 0;
  @State consecutiveDays: number = 0;

  // 测验数据
  @State quizCount: number = 0;
  @State wrongUnmastered: number = 0;

  // 收藏数据
  @State collectCount: number = 0;

  // 我的数据
  @State noteCount: number = 0;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  async aboutToAppear(): Promise<void> {
    await this.loadAllData();
  }

  onPageShow(): void {
    this.loadAllData();
  }

  async loadAllData(): Promise<void> {
    this.loading = true;
    try {
      const now: Date = new Date();
      const year: number = now.getFullYear();
      const month: number = now.getMonth() + 1;

      // 并行加载所有互不依赖的数据
      const results = await Promise.all([
        PoemModel.getTodayPoem(),
        CheckInModel.isCheckedIn(),
        CheckInModel.getStats(year, month),
        QuizModel.getStats(),
        WrongModel.countUnmastered(),
        CollectModel.countAll(),
        NoteModel.countAll()
      ]);

      const poem = results[0] as Poem | null;
      const checkedIn = results[1] as boolean;
      const stats = results[2];
      const qStats = results[3] as QuizStats;
      const unmastered = results[4] as number;
      const collectCnt = results[5] as number;
      const noteCnt = results[6] as number;

      this.todayPoem = poem;
      if (poem !== null) {
        this.collected = await CollectModel.isCollected(poem.id);
      }
      this.todayChecked = checkedIn;
      this.checkinDays = stats.totalDays;
      this.consecutiveDays = stats.consecutiveDays;
      this.quizCount = qStats.count;
      this.wrongUnmastered = unmastered;
      this.collectCount = collectCnt;
      this.noteCount = noteCnt;
    } catch (e) {
      Logger.error(TAG, `loadAllData failed: ${JSON.stringify(e)}`);
    }
    this.loading = false;
  }

  build() {
    Scroll() {
      Column({ space: 24 }) {
        // 软件名称 + 标语
        Column({ space: 2 }) {
          Text('诗路诗词学习')
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          Text('\u6D4F\u89C8 \u00B7 \u641C\u7D22 \u00B7 \u7B14\u8BB0 \u00B7 \u6536\u85CF \u00B7 \u6253\u5361 \u00B7 \u6D4B\u9A8C')
            .fontSize(12)
            .fontColor('#999999')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ top: 16 })

        // 搜索框
        Row({ space: 8 }) {
          Text('🔍')
            .fontSize(16)
          Text('搜索诗名、作者或诗句...')
            .fontSize(15)
            .fontColor('#999999')
            .layoutWeight(1)
        }
        .width('100%')
        .height(44)
        .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
        .borderRadius(10)
        .padding({ left: 14, right: 14 })
        .onClick(() => {
          router.pushUrl({ url: Constant.ROUTE_SEARCH_PAGE });
        })

        // 今日推荐
        this.TodayBuilder()

        // 9宫格功能入口
        Column({ space: 14 }) {
          // 第一行：诗词列表 / 背诵打卡 / 诗词测验
          Row({ space: 14 }) {
            this.GridItem('\u{1F4DA}', '\u8BD7\u8BCD\u5217\u8868', Constant.ROUTE_POEM_LIST, '#EDE9F8')
            this.GridItem('\u{1F4C5}', '\u80CC\u8BF5\u6253\u5361', Constant.ROUTE_CHECK_IN, '#E8F5E9')
            this.GridItem('\u{1F4DD}', '\u8BD7\u8BCD\u6D4B\u9A8C', Constant.ROUTE_QUIZ_PAGE, '#FCE4EC')
          }
          .width('100%')

          // 第二行：收藏 / 笔记 / 错题本
          Row({ space: 14 }) {
            this.GridItem('\u2B50', '\u6536\u85CF', Constant.ROUTE_COLLECT_LIST, '#FFF3E0')
            this.GridItem('\u{1F4DD}', '\u7B14\u8BB0', Constant.ROUTE_NOTE_LIST, '#E3F2FD')
            this.GridItem('\u{1F4D5}', '\u9519\u9898\u672C', Constant.ROUTE_WRONG_BOOK, '#FFF8E1')
          }
          .width('100%')

          // 第三行：测验记录 / 个人中心
          Row({ space: 14 }) {
            this.GridItem('\u{1F4D6}', '\u6D4B\u9A8C\u8BB0\u5F55', Constant.ROUTE_QUIZ_RECORD, '#E0F7FA')
            this.GridItem('\u{1F464}', '\u4E2A\u4EBA\u4E2D\u5FC3', Constant.ROUTE_MINE, '#F3E5F5')
          }
          .width('100%')
        }
        .width('100%')
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 28 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.darkMode ? '#121212' : '#F5F5F5')
  }

  @Builder
  TodayBuilder() {
    Column({ space: 18 }) {
      Row({ space: 8 }) {
        Text('\u4ECA\u65E5\u63A8\u8350')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
        if (this.todayChecked) {
          Text('\u4ECA\u65E5\u5DF2\u6253\u5361 \u2713')
            .fontSize(11)
            .fontColor(Color.White)
            .padding({ left: 7, right: 7, top: 2, bottom: 2 })
            .backgroundColor('#4CAF50')
            .borderRadius(8)
        }
      }
      .width('100%')

      if (this.loading) {
        Row() {
          LoadingProgress()
            .width(32)
            .height(32)
            .color('#5D4F92')
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ top: 28, bottom: 28 })
      } else if (this.todayPoem === null) {
        EmptyView({ title: '\u6682\u65E0\u63A8\u8350\u8BD7\u8BCD', subtitle: '\u8BF7\u7B49\u5F85\u9884\u7F6E\u6570\u636E\u5B8C\u6210' })
      } else {
        Column({ space: 14 }) {
          // 诗名（居中）
          Text(this.todayPoem ? this.todayPoem.title : '')
            .fontSize(21)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
            .width('100%')
            .textAlign(TextAlign.Center)

          // 朝代 + 作者（居中）
          Row({ space: 8 }) {
            Text(this.todayPoem ? this.todayPoem.dynasty : '')
              .fontSize(12)
              .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .backgroundColor(this.darkMode ? '#2A2440' : '#EDE9F8')
              .borderRadius(4)
            Text(this.todayPoem ? this.todayPoem.author : '')
              .fontSize(13)
              .fontColor(this.darkMode ? '#CCCCCC' : '#666666')
            if (this.collected) {
              Text('\u2605 \u5DF2\u6536\u85CF')
                .fontSize(11)
                .fontColor('#FF9800')
            }
          }
          .justifyContent(FlexAlign.Center)
          .width('100%')

          // 诗句（居中）
          Text((this.todayPoem ? this.todayPoem.content : '').replace(/\n/g, '\n'))
            .fontSize(15)
            .fontColor(this.darkMode ? '#DDDDDD' : '#333333')
            .lineHeight(27)
            .width('100%')
            .textAlign(TextAlign.Center)

          if ((this.todayPoem ? this.todayPoem.translation : '').length > 0) {
            Text(this.todayPoem ? this.todayPoem.translation : '')
              .fontSize(12)
              .fontColor(this.darkMode ? '#999999' : '#999999')
              .lineHeight(19)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
              .textAlign(TextAlign.Start)
          }

          Row({ space: 12 }) {
            Button('\u67E5\u770B\u8BE6\u60C5')
              .fontSize(14)
              .height(36)
              .backgroundColor('#5D4F92')
              .layoutWeight(1)
              .borderRadius(8)
              .onClick(() => {
                if (this.todayPoem === null) {
                  return;
                }
                const params: Record<string, number | string> = {};
                params[Constant.PARAM_POEM_ID] = this.todayPoem.id;
                params[Constant.PARAM_FROM] = Constant.ROUTE_INDEX;
                router.pushUrl({ url: Constant.ROUTE_POEM_DETAIL, params: params });
              })
            Button(this.todayChecked ? '\u5DF2\u6253\u5361' : '\u53BB\u6253\u5361')
              .fontSize(14)
              .height(36)
              .backgroundColor(this.todayChecked ? '#999999' : '#4CAF50')
              .layoutWeight(1)
              .borderRadius(8)
              .enabled(!this.todayChecked)
              .onClick(() => {
                router.pushUrl({ url: Constant.ROUTE_CHECK_IN });
              })
          }
          .width('100%')
        }
        .width('100%')
        .padding(18)
        .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
        .borderRadius(14)
        .shadow({ radius: 8, color: '#14000000', offsetY: 3 })
      }
    }
    .width('100%')
  }

  @Builder
  GridItem(icon: string, label: string, route: string, bgColor: string) {
    Column({ space: 8 }) {
      Text(icon)
        .fontSize(28)
      Text(label)
        .fontSize(13)
        .fontColor(this.darkMode ? '#DDDDDD' : '#333333')
        .fontWeight(FontWeight.Medium)
    }
    .layoutWeight(1)
    .padding({ top: 20, bottom: 16 })
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .borderRadius(14)
    .shadow({ radius: 4, color: '#0D000000', offsetY: 1 })
    .onClick(() => {
      router.pushUrl({ url: route });
    })
  }
}
