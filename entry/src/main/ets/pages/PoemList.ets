import { router, LengthMetrics } from '@kit.ArkUI';
import { Poem } from '../entity/Poem';
import { PoemModel } from '../model/PoemModel';
import { CollectModel } from '../model/CollectModel';
import { Constant } from '../common/Constant';
import { PoemCard } from '../components/PoemCard';
import { EmptyView } from '../components/EmptyView';
import { PageHeader } from '../components/PageHeader';
import { Logger } from '../common/Logger';
import { ArrayDataSource } from '../common/ArrayDataSource';
import { ErrorHandler } from '../common/ErrorHandler';
import { Theme } from '../common/Theme';

const TAG: string = 'PoemList';

@Entry
@Component
struct PoemList {
  private poemSource: ArrayDataSource<Poem> = new ArrayDataSource<Poem>();
  private loadSeq: number = 0;
  @State collectedIds: number[] = [];
  @State page: number = 0;
  @State hasMore: boolean = true;
  @State loading: boolean = true;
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
    // 使在途查询失效，并释放 loading 让本次加载能立即启动
    this.loadSeq++;
    this.page = 0;
    this.hasMore = true;
    this.loading = false;
    this.poemSource.clear();
    await this.loadMore();
    await this.refreshCollected();
  }

  async refreshCollected(): Promise<void> {
    const ids: number[] = await CollectModel.getAllPoemIds();
    if (ids.join(',') !== this.collectedIds.join(',')) {
      this.collectedIds = ids;
      this.poemSource.notifyDataReload();
    }
  }

  async loadMore(): Promise<void> {
    if (this.loading || !this.hasMore) {
      return;
    }
    // 请求快照：切筛选后旧请求的结果一律丢弃，避免旧数据回填 / page 错位
    const seq: number = this.loadSeq;
    const pageNum: number = this.page;
    const dynasty: string = this.selectedDynasty;
    const author: string = this.selectedAuthor;
    this.loading = true;
    try {
      const batch: Poem[] = await PoemModel.queryPage(pageNum, dynasty, author);
      if (seq === this.loadSeq) {
        if (batch.length < Constant.PAGE_SIZE) {
          this.hasMore = false;
        }
        if (pageNum === 0) {
          this.poemSource.setData(batch);
        } else {
          this.poemSource.appendData(batch);
        }
        this.page = pageNum + 1;
        if (dynasty.length > 0) {
          this.authors = await PoemModel.getAuthors(dynasty);
        } else {
          this.authors = [];
        }
        Logger.info(TAG, `loadMore page=${this.page} size=${batch.length}`);
      }
    } catch (e) {
      if (seq === this.loadSeq) {
        ErrorHandler.handle(TAG, 'loadMore', e, '加载诗词失败');
      }
    }
    if (seq === this.loadSeq) {
      this.loading = false;
    }
  }

  private hasFilter(): boolean {
    return this.selectedDynasty.length > 0 || this.selectedAuthor.length > 0;
  }

  async clearFilter(): Promise<void> {
    this.selectedDynasty = '';
    this.selectedAuthor = '';
    this.authors = [];
    await this.reload();
  }

  build() {
    Column({ space: 0 }) {
      PageHeader({
        title: $r('app.string.page_poem_list'),
        rightText: $r('app.string.action_filter'),
        hasRight: true,
        rightColor: this.showFilter || this.selectedDynasty.length > 0 ? '#5D4F92' : '#666666',
        onRight: () => {
          this.showFilter = !this.showFilter;
        }
      })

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

      if (this.poemSource.totalCount() === 0 && !this.loading) {
        EmptyView({
          title: this.hasFilter() ? '没有符合条件的诗词' : '暂时没有诗词',
          subtitle: this.hasFilter() ? '试试切换朝代或作者筛选' : '数据可能还没准备好，稍后重试',
          actionText: this.hasFilter() ? '清空筛选' : '重新加载',
          onAction: () => {
            if (this.hasFilter()) {
              this.clearFilter();
            } else {
              this.reload();
            }
          }
        }).width('100%')
        .padding({ top: 120 })
      } else {
        List({ space: 12 }) {
          LazyForEach(this.poemSource, (p: Poem, idx: number) => {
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
    .backgroundColor(Theme.pageBg(this.darkMode))
    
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
    .border({ width: { bottom: 1 }, color: this.darkMode ? '#333333' : '#E5E5E5' })
  }
}
