import { router } from '@kit.ArkUI';
import { Poem } from '../entity/Poem';
import { PoemModel } from '../model/PoemModel';
import { CollectModel } from '../model/CollectModel';
import { CheckInModel } from '../model/CheckInModel';
import { Constant } from '../common/Constant';
import { EmptyView } from '../components/EmptyView';
import { ErrorHandler } from '../common/ErrorHandler';
import { Theme } from '../common/Theme';

const TAG: string = 'Index';

@Entry
@Component
struct Index {
  // 首页数据
  @State todayPoem: Poem | null = null;
  @State todayChecked: boolean = false;
  @State collected: boolean = false;
  @State loading: boolean = true;

  // 今日推荐 + 收藏状态
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  onPageShow(): void {
    this.loadAllData();
  }

  async loadAllData(): Promise<void> {
    this.loading = true;
    try {
      const results = await Promise.all([
        PoemModel.getTodayPoem(),
        CheckInModel.isCheckedIn()
      ]);

      const poem = results[0] as Poem | null;
      const checkedIn = results[1] as boolean;

      this.todayPoem = poem;
      if (poem !== null) {
        this.collected = await CollectModel.isCollected(poem.id);
      }
      this.todayChecked = checkedIn;
    } catch (e) {
      ErrorHandler.handle(TAG, 'loadAllData', e, '加载首页数据失败');
    }
    this.loading = false;
  }

  build() {
    Scroll() {
      Column({ space: 24 }) {
        // 软件名称 + 标语
        Column({ space: 2 }) {
          Text($r('app.string.index_title'))
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          Text($r('app.string.index_subtitle'))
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
          Text($r('app.string.index_search_placeholder'))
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

        // 功能入口
        Column({ space: 14 }) {
          // 第一行：诗词列表 / 背诵打卡
          Row({ space: 14 }) {
            this.GridItem('\u{1F4DA}', $r('app.string.index_poem_list'), Constant.ROUTE_POEM_LIST, '#EDE9F8')
            this.GridItem('\u{1F4C5}', $r('app.string.index_check_in'), Constant.ROUTE_CHECK_IN, '#E8F5E9')
          }
          .width('100%')

          // 第二行：诗词测验 / 收藏
          Row({ space: 14 }) {
            this.GridItem('\u{1F4DD}', $r('app.string.index_quiz'), Constant.ROUTE_QUIZ_PAGE, '#FCE4EC')
            this.GridItem('\u2B50', $r('app.string.index_collect'), Constant.ROUTE_COLLECT_LIST, '#FFF3E0')
          }
          .width('100%')

          // 第三行：笔记 / 错题本
          Row({ space: 14 }) {
            this.GridItem('\u{1F4DD}', $r('app.string.index_notes'), Constant.ROUTE_NOTE_LIST, '#E3F2FD')
            this.GridItem('\u{1F4D5}', $r('app.string.index_wrong_book'), Constant.ROUTE_WRONG_BOOK, '#FFF8E1')
          }
          .width('100%')

          // 第四行：测验记录 / 个人中心
          Row({ space: 14 }) {
            this.GridItem('\u{1F4D6}', $r('app.string.index_quiz_record'), Constant.ROUTE_QUIZ_RECORD, '#E0F7FA')
            this.GridItem('\u{1F464}', $r('app.string.index_mine'), Constant.ROUTE_MINE, '#F3E5F5')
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
    .backgroundColor(Theme.pageBg(this.darkMode))
  }

  @Builder
  TodayBuilder() {
    Column({ space: 18 }) {
      Row({ space: 8 }) {
        Text($r('app.string.index_today'))
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
        if (this.todayChecked) {
          Text($r('app.string.index_today_checked'))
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
        EmptyView({ title: $r('app.string.index_no_today'), subtitle: $r('app.string.index_no_today_subtitle') })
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
              Text($r('app.string.index_collected'))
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
            Button($r('app.string.index_view_detail'))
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
            Button(this.todayChecked ? $r('app.string.index_checked') : $r('app.string.index_go_checkin'))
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
  GridItem(icon: string, label: ResourceStr, route: string, bgColor: string) {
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
    .backgroundColor(this.darkMode ? '#1E1E1E' : bgColor)
    .borderRadius(14)
    .shadow({ radius: 4, color: '#0D000000', offsetY: 1 })
    .onClick(() => {
      router.pushUrl({ url: route });
    })
  }
}
