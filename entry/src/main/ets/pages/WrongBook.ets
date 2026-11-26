import { WrongQuestion } from '../entity/WrongQuestion';
import { WrongModel } from '../model/WrongModel';
import { Constant } from '../common/Constant';
import { WrongItem } from '../components/WrongItem';
import { ToastUtil } from '../common/ToastUtil';
import { EmptyView } from '../components/EmptyView';
import { PageHeader } from '../components/PageHeader';
import { router } from '@kit.ArkUI';
import { Theme } from '../common/Theme';
import { ErrorHandler } from '../common/ErrorHandler';
import { ArrayDataSource } from '../common/ArrayDataSource';

const TAG: string = 'WrongBook';

@Entry
@Component
struct WrongBook {
  private itemSource: ArrayDataSource<WrongQuestion> = new ArrayDataSource<WrongQuestion>();
  @State filterMastered: boolean = false;
  @State loading: boolean = true;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  async aboutToAppear(): Promise<void> {
    const params = router.getParams() as Record<string, Object> | undefined;
    if (params !== undefined && params !== null) {
      const f = params[Constant.PARAM_FILTER_MASTERED];
      if (f !== undefined && f !== null) {
        this.filterMastered = f as boolean;
      }
    }
    // 由 onPageShow 统一触发加载，避免冷启动重复查询
  }

  async load(): Promise<void> {
    this.loading = true;
    try {
      this.itemSource.setData(await WrongModel.listAll(this.filterMastered));
    } catch (e) {
      ErrorHandler.handle(TAG, 'load', e, '加载错题本失败');
    }
    this.loading = false;
  }

  async toggleMastered(w: WrongQuestion): Promise<void> {
    await WrongModel.update(w.id, !w.mastered);
    await this.load();
    ToastUtil.show(w.mastered ? '已标记为未掌握' : '已标记为掌握', 1200);
  }

  async removeOne(w: WrongQuestion): Promise<void> {
    await WrongModel.remove(w.id);
    await this.load();
    ToastUtil.show('已从错题本移除', 1200);
  }

  async clearAll(): Promise<void> {
    try {
      const idx: number = await ToastUtil.confirm('清空错题本', '将清空全部错题记录，操作不可恢复。确定继续？', '确认清空');
      if (idx !== 1) {
        return;
      }
      await WrongModel.clearAll();
      await this.load();
      ToastUtil.show('错题本已清空', 1200);
    } catch (e) {
      ErrorHandler.handle(TAG, 'clear wrong book', e, '清空错题本失败');
    }
  }

  async startPractice(): Promise<void> {
    if (this.itemSource.totalCount() === 0) {
      ToastUtil.show('当前没有可重练的错题', 1500);
      return;
    }
    router.pushUrl({ url: Constant.ROUTE_QUIZ_PAGE });
  }

  build() {
    Column({ space: 0 }) {
      PageHeader({
        title: $r('app.string.page_wrong_book'),
        rightText: $r('app.string.action_clear'),
        hasRight: this.itemSource.totalCount() > 0,
        rightColor: '#F44336',
        bottomPadding: 8,
        onRight: () => {
          this.clearAll();
        }
      })

      Row({ space: 12 }) {
        Text('全部')
          .fontSize(13)
          .fontColor(!this.filterMastered ? Color.White : '#666666')
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .backgroundColor(!this.filterMastered ? '#5D4F92' : this.darkMode ? '#2A2A2A' : '#F0F0F0')
          .borderRadius(16)
          .onClick(() => {
            this.filterMastered = false;
            this.load();
          })
        Text('仅未掌握')
          .fontSize(13)
          .fontColor(this.filterMastered ? Color.White : '#666666')
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .backgroundColor(this.filterMastered ? '#5D4F92' : this.darkMode ? '#2A2A2A' : '#F0F0F0')
          .borderRadius(16)
          .onClick(() => {
            this.filterMastered = true;
            this.load();
          })
        Text(`共 ${this.itemSource.totalCount()} 题`)
          .fontSize(12)
          .fontColor('#999999')
          .layoutWeight(1)
          .textAlign(TextAlign.End)
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 8 })

      if (this.loading) {
        Row() {
          LoadingProgress()
            .width(36)
            .height(36)
            .color('#5D4F92')
        }
        .width('100%')
        .padding({ top: 50 })
      } else if (this.itemSource.totalCount() === 0) {
        EmptyView({
          title: this.filterMastered ? '没有未掌握的错题' : '错题本是空的',
          subtitle: '完成测验后，答错的题目会自动收进这里',
          icon: '📕',
          actionText: '去做测验',
          onAction: () => {
            router.pushUrl({ url: Constant.ROUTE_QUIZ_PAGE });
          }
        })
      } else {
        Column({ space: 0 }) {
          List({ space: 12 }) {
            LazyForEach(this.itemSource, (w: WrongQuestion) => {
              ListItem() {
                WrongItem({
                  wrong: w,
                  onToggleMastered: (item: WrongQuestion) => {
                    this.toggleMastered(item);
                  },
                  onDelete: (item: WrongQuestion) => {
                    this.removeOne(item);
                  }
                })
              }
            }, (w: WrongQuestion) => `${w.id}_${w.mastered}_${w.createdAt}`)
          }
          .layoutWeight(1)
          .width('100%')
          .padding({ left: 16, right: 16 })
          .scrollBar(BarState.Auto)
        }
        .layoutWeight(1)
        .width('100%')
        .alignItems(HorizontalAlign.Center)

        Button(`从错题重练（${this.itemSource.totalCount()} 题）`)
          .fontSize(15)
          .height(46)
          .width('calc(100% - 32px)')
          .margin({ left: 16, right: 16, top: 8, bottom: 20 })
          .backgroundColor('#5D4F92')
          .onClick(() => {
            this.startPractice();
          })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.pageBg(this.darkMode))
    
  }

  onPageShow(): void {
    this.load();
  }
}
