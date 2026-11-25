import { WrongQuestion } from '../entity/WrongQuestion';
import { WrongModel } from '../model/WrongModel';
import { Constant } from '../common/Constant';
import { WrongItem } from '../components/WrongItem';
import { ToastUtil } from '../common/ToastUtil';
import { EmptyView } from '../components/EmptyView';
import { router } from '@kit.ArkUI';
import { Logger } from '../common/Logger';

const TAG: string = 'WrongBook';

@Entry
@Component
struct WrongBook {
  @State items: WrongQuestion[] = [];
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
    await this.load();
  }

  async load(): Promise<void> {
    this.loading = true;
    try {
      this.items = await WrongModel.listAll(this.filterMastered);
    } catch (e) {
      Logger.error(TAG, `load failed: ${JSON.stringify(e)}`);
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
    await WrongModel.clearAll();
    await this.load();
    ToastUtil.show('错题本已清空', 1200);
  }

  async startPractice(): Promise<void> {
    if (this.items.length === 0) {
      ToastUtil.show('当前没有可重练的错题', 1500);
      return;
    }
    router.pushUrl({ url: Constant.ROUTE_QUIZ_PAGE });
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
        Text('错题本')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
        if (this.items.length > 0) {
          Text('清空')
            .fontSize(14)
            .fontColor('#F44336')
            .onClick(() => {
              this.clearAll();
            })
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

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
        Text(`共 ${this.items.length} 题`)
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
      } else if (this.items.length === 0) {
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
            ForEach(this.items, (w: WrongQuestion) => {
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

        Button(`从错题重练（${this.items.length} 题）`)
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
    .backgroundColor(this.darkMode ? '#121212' : '#F5F5F5')
    
  }

  onPageShow(): void {
    this.load();
  }
}
