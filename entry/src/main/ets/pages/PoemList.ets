import { router, LengthMetrics } from '@kit.ArkUI';
import { Poem } from '../entity/Poem';
import { PoemModel } from '../model/PoemModel';
import { CollectModel } from '../model/CollectModel';
import { Constant } from '../common/Constant';
import { PoemCard } from '../components/PoemCard';
import { EmptyView } from '../components/EmptyView';
import { Logger } from '../common/Logger';

const TAG: string = 'PoemList';

@Entry
@Component
struct PoemList {
  @State poems: Poem[] = [];
  @State collectedIds: number[] = [];
  @State page: number = 0;
  @State hasMore: boolean = true;
  @State loading: boolean = false;
  @State dynasties: string[] = [];
  @State authors: string[] = [];
  @State selectedDynasty: string = '';
  @State selectedAuthor: string = '';
  @State showFilter: boolean = false;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  async aboutToAppear(): Promise<void> {
    const params = router.getParams() as Record<string, Object>;
    if (params !== undefined && params !== null) {
      const dy = params[Constant.PARAM_DYNASTY] as string;
      const au = params[Constant.PARAM_AUTHOR] as string;
      if (dy !== undefined && dy !== null && dy.length > 0) {
        this.selectedDynasty = dy;
      }
      if (au !== undefined && au !== null && au.length > 0) {
        this.selectedAuthor = au;
      }
    }
    this.dynasties = await PoemModel.getDynasties();
    await this.reload();
  }

  async reload(): Promise<void> {
    this.page = 0;
    this.hasMore = true;
    this.poems = [];
    await this.loadMore();
    await this.refreshCollected();
  }

  async refreshCollected(): Promise<void> {
    this.collectedIds = await CollectModel.getAllPoemIds();
  }

  async loadMore(): Promise<void> {
    if (this.loading || !this.hasMore) {
      return;
    }
    this.loading = true;
    try {
      const batch: Poem[] = await PoemModel.queryPage(this.page, this.selectedDynasty, this.selectedAuthor);
      if (batch.length < Constant.PAGE_SIZE) {
        this.hasMore = false;
      }
      if (this.page === 0) {
        this.poems = batch;
      } else {
        this.poems = this.poems.concat(batch);
      }
      this.page = this.page + 1;
      if (this.selectedDynasty.length > 0) {
        this.authors = await PoemModel.getAuthors(this.selectedDynasty);
      } else {
        this.authors = [];
      }
      Logger.info(TAG, `loadMore page=${this.page} size=${batch.length}`);
    } catch (e) {
      Logger.error(TAG, `loadMore failed: ${JSON.stringify(e)}`);
    }
    this.loading = false;
  }

  async clearFilter(): Promise<void> {
    this.selectedDynasty = '';
    this.selectedAuthor = '';
    this.authors = [];
    await this.reload();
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
        Text('诗词列表')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
        Text('筛选')
          .fontSize(14)
          .fontColor(this.showFilter || this.selectedDynasty.length > 0 ? '#5D4F92' : '#666666')
          .onClick(() => {
            this.showFilter = !this.showFilter;
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      if (this.showFilter) {
        this.FilterBuilder()
      }

      if (this.selectedDynasty.length > 0 || this.selectedAuthor.length > 0) {
        Row({ space: 8 }) {
          if (this.selectedDynasty.length > 0) {
            Text(`朝代：${this.selectedDynasty} ✕`)
              .fontSize(12)
              .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              .backgroundColor(this.darkMode ? '#2A2440' : '#EDE9F8')
              .borderRadius(12)
              .onClick(() => {
                this.selectedDynasty = '';
                this.selectedAuthor = '';
                this.reload();
              })
          }
          if (this.selectedAuthor.length > 0) {
            Text(`作者：${this.selectedAuthor} ✕`)
              .fontSize(12)
              .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              .backgroundColor(this.darkMode ? '#2A2440' : '#EDE9F8')
              .borderRadius(12)
              .onClick(() => {
                this.selectedAuthor = '';
                this.reload();
              })
          }
          Text('清空筛选')
            .fontSize(12)
            .fontColor('#F44336')
            .onClick(() => {
              this.clearFilter();
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 8 })
      }

      if (this.poems.length === 0 && !this.loading) {
        EmptyView({
          title: '没有符合条件的诗词',
          subtitle: '试试切换朝代或作者筛选',
          actionText: '清空筛选',
          onAction: () => {
            this.clearFilter();
          }
        }).width('100%')
        .padding({ top: 120 })
      } else {
        List({ space: 12 }) {
          ForEach(this.poems, (p: Poem, idx: number) => {
            ListItem() {
              PoemCard({
                poem: p,
                collected: this.collectedIds.indexOf(p.id) >= 0,
                showIndex: idx + 1
              })
            }
          }, (p: Poem) => `${p.id}_${p.title}`)

          ListItem() {
            Column({ space: 8 }) {
              if (this.loading) {
                LoadingProgress()
                  .width(28)
                  .height(28)
                  .color('#5D4F92')
                Text('加载中…')
                  .fontSize(12)
                  .fontColor('#999999')
              } else if (!this.hasMore) {
                Text('— 已经到底啦 —')
                  .fontSize(12)
                  .fontColor('#999999')
              } else {
                Text('上拉加载更多')
                  .fontSize(12)
                  .fontColor('#999999')
              }
            }
            .width('100%')
            .padding({ top: 16, bottom: 24 })
            .justifyContent(FlexAlign.Center)
          }
        }
        .layoutWeight(1)
        .width('100%')
        .padding({ left: 16, right: 16 })
        .scrollBar(BarState.Auto)
        .edgeEffect(EdgeEffect.Spring)
        .onReachEnd(() => {
          this.loadMore();
        })
        .onReachStart(() => {
        })
        .cachedCount(6)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.darkMode ? '#121212' : '#F5F5F5')
    
  }

  onPageShow(): void {
    this.refreshCollected();
  }

  @Builder
  FilterBuilder() {
    Column({ space: 12 }) {
      Column({ space: 8 }) {
        Text('朝代')
          .fontSize(13)
          .fontColor('#999999')
          .width('100%')
        Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(8) } }) {
          ForEach(['', ...this.dynasties], (d: string) => {
            Text(d.length > 0 ? d : '全部')
              .fontSize(13)
              .fontColor(this.selectedDynasty === d ? Color.White : this.darkMode ? '#DDDDDD' : '#333333')
              .padding({ left: 14, right: 14, top: 6, bottom: 6 })
              .backgroundColor(this.selectedDynasty === d ? '#5D4F92' : this.darkMode ? '#2A2A2A' : '#F0F0F0')
              .borderRadius(16)
              .onClick(() => {
                this.selectedDynasty = d;
                this.selectedAuthor = '';
                this.reload();
              })
          }, (d: string) => `dy_${d}`)
        }
        .width('100%')
      }
      .width('100%')

      if (this.selectedDynasty.length > 0 && this.authors.length > 0) {
        Column({ space: 8 }) {
          Text('作者')
            .fontSize(13)
            .fontColor('#999999')
            .width('100%')
          Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(8) } }) {
            ForEach(['', ...this.authors], (a: string) => {
              Text(a.length > 0 ? a : '全部')
                .fontSize(13)
                .fontColor(this.selectedAuthor === a ? Color.White : this.darkMode ? '#DDDDDD' : '#333333')
                .padding({ left: 14, right: 14, top: 6, bottom: 6 })
                .backgroundColor(this.selectedAuthor === a ? '#5D4F92' : this.darkMode ? '#2A2A2A' : '#F0F0F0')
                .borderRadius(16)
                .onClick(() => {
                  this.selectedAuthor = a;
                  this.reload();
                })
            }, (a: string) => `au_${a}`)
          }
          .width('100%')
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 4, bottom: 12 })
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .border({ width: { bottom: 1 }, color: '#E5E5E5' })
  }
}
