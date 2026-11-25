import { CollectModel } from '../model/CollectModel';
import { NoteModel } from '../model/NoteModel';
import { WrongModel } from '../model/WrongModel';
import { CheckInModel } from '../model/CheckInModel';
import { QuizModel, QuizStats } from '../model/QuizModel';
import { DatabaseHelper } from '../model/DatabaseHelper';
import { PreferencesUtil } from '../common/PreferencesUtil';
import { Constant } from '../common/Constant';
import { router } from '@kit.ArkUI';
import { Logger } from '../common/Logger';
import { ToastUtil } from '../common/ToastUtil';

const TAG: string = 'Mine';

@Entry
@Component
struct Mine {
  @State checkinDays: number = 0;
  @State consecutiveDays: number = 0;
  @State quizStats: QuizStats = new QuizStats();
  @State collectCount: number = 0;
  @State noteCount: number = 0;
  @State wrongUnmastered: number = 0;
  @State clearing: boolean = false;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  async aboutToAppear(): Promise<void> {
    await this.load();
    const dark: boolean = await PreferencesUtil.getInstance()
      .getBoolean(Constant.STORAGE_DARK_MODE, false);
    this.darkMode = dark;
  }

  async load(): Promise<void> {
    try {
      const now: Date = new Date();
      // 逐个查询并记录日志
      const stats = await CheckInModel.getStats(now.getFullYear(), now.getMonth() + 1);
      this.checkinDays = stats.totalDays;
      this.consecutiveDays = stats.consecutiveDays;
      
      this.quizStats = await QuizModel.getStats();
      
      this.collectCount = await CollectModel.countAll();
      
      this.noteCount = await NoteModel.countAll();
      
      this.wrongUnmastered = await WrongModel.countUnmastered();
      
    } catch (e) {
      Logger.error(TAG, `load failed: ${JSON.stringify(e)}`);
    }
  }

  async toggleDarkMode(isOn: boolean): Promise<void> {
    this.darkMode = isOn;
    await PreferencesUtil.getInstance().putBoolean(Constant.STORAGE_DARK_MODE, isOn);
    ToastUtil.show(isOn ? '已开启夜间模式' : '已关闭夜间模式', 1200);
  }

  async clearAllData(): Promise<void> {
    const index: number = await ToastUtil.confirm(
      '清空全部数据',
      '将清空收藏、打卡、笔记、测验记录、错题与搜索历史，预置诗词保留。此操作不可恢复，确定继续？',
      '确认清空');
    if (index === 1) {
      this.clearing = true;
      try {
        await DatabaseHelper.getInstance().clearBusinessTables();
        await PreferencesUtil.getInstance().putBoolean(Constant.STORAGE_FIRST_INIT, false);
        await this.load();
        ToastUtil.show('已清空业务数据', 2000);
      } catch (e) {
        Logger.error(TAG, `clear failed: ${JSON.stringify(e)}`);
        ToastUtil.show('清空失败', 2000);
      }
      this.clearing = false;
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
        Text('个人中心')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      Scroll() {
        Column({ space: 16 }) {
          this.StatsBuilder()
          this.SettingBuilder()
          this.DataBuilder()
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 12 })
      }
      .layoutWeight(1)
      .width('100%')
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
    Column({ space: 10 }) {
      Text('学习统计')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
        .width('100%')

      // 第一行：打卡
      Row({ space: 8 }) {
        Column({ space: 4 }) {
          Text(this.checkinDays.toString())
            .fontSize(22).fontWeight(FontWeight.Bold).fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          Text('打卡总天数').fontSize(11).fontColor('#999999').maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }.layoutWeight(1).padding({ top: 20, bottom: 20 })
        .backgroundColor(this.darkMode ? '#252525' : '#FAFAFA')
        .borderRadius(12).alignItems(HorizontalAlign.Center)

        Column({ space: 4 }) {
          Text(this.consecutiveDays.toString())
            .fontSize(22).fontWeight(FontWeight.Bold).fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          Text('连续天数').fontSize(11).fontColor('#999999').maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }.layoutWeight(1).padding({ top: 20, bottom: 20 })
        .backgroundColor(this.darkMode ? '#252525' : '#FAFAFA')
        .borderRadius(12).alignItems(HorizontalAlign.Center)
      }
      .width('100%')

      // 第二行：测验
      Row({ space: 8 }) {
        Column({ space: 4 }) {
          Text(Math.round(this.quizStats.avgRate * 100).toString())
            .fontSize(22).fontWeight(FontWeight.Bold).fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          Text('测验平均分').fontSize(11).fontColor('#999999').maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }.layoutWeight(1).padding({ top: 20, bottom: 20 })
        .backgroundColor(this.darkMode ? '#252525' : '#FAFAFA')
        .borderRadius(12).alignItems(HorizontalAlign.Center)

        Column({ space: 4 }) {
          Text(this.quizStats.maxScore.toString())
            .fontSize(22).fontWeight(FontWeight.Bold).fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          Text('测验最高分').fontSize(11).fontColor('#999999').maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }.layoutWeight(1).padding({ top: 20, bottom: 20 })
        .backgroundColor(this.darkMode ? '#252525' : '#FAFAFA')
        .borderRadius(12).alignItems(HorizontalAlign.Center)

        Column({ space: 4 }) {
          Text(this.quizStats.count.toString())
            .fontSize(22).fontWeight(FontWeight.Bold).fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          Text('测验次数').fontSize(11).fontColor('#999999').maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }.layoutWeight(1).padding({ top: 20, bottom: 20 })
        .backgroundColor(this.darkMode ? '#252525' : '#FAFAFA')
        .borderRadius(12).alignItems(HorizontalAlign.Center)
      }
      .width('100%')

      // 第三行：收藏/笔记/错题
      Row({ space: 8 }) {
        Column({ space: 4 }) {
          Text(this.collectCount.toString())
            .fontSize(22).fontWeight(FontWeight.Bold).fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          Text('收藏总数').fontSize(11).fontColor('#999999').maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }.layoutWeight(1).padding({ top: 20, bottom: 20 })
        .backgroundColor(this.darkMode ? '#252525' : '#FAFAFA')
        .borderRadius(12).alignItems(HorizontalAlign.Center)

        Column({ space: 4 }) {
          Text(this.noteCount.toString())
            .fontSize(22).fontWeight(FontWeight.Bold).fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          Text('笔记总数').fontSize(11).fontColor('#999999').maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }.layoutWeight(1).padding({ top: 20, bottom: 20 })
        .backgroundColor(this.darkMode ? '#252525' : '#FAFAFA')
        .borderRadius(12).alignItems(HorizontalAlign.Center)

        Column({ space: 4 }) {
          Text(this.wrongUnmastered.toString())
            .fontSize(22).fontWeight(FontWeight.Bold).fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          Text('未掌握错题').fontSize(11).fontColor('#999999').maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }.layoutWeight(1).padding({ top: 20, bottom: 20 })
        .backgroundColor(this.darkMode ? '#252525' : '#FAFAFA')
        .borderRadius(12).alignItems(HorizontalAlign.Center)
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .borderRadius(14)
  }

  @Builder
  SettingBuilder() {
    Column({ space: 0 }) {
      Text('设置')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
        .width('100%')
        .padding({ bottom: 10 })

      Row({ space: 8 }) {
        Text('夜间模式')
          .fontSize(15)
          .fontColor(this.darkMode ? '#DDDDDD' : '#333333')
          .layoutWeight(1)
        Toggle({ type: ToggleType.Switch, isOn: this.darkMode })
          .selectedColor('#5D4F92')
          .onChange((isOn: boolean) => {
            this.toggleDarkMode(isOn);
          })
      }
      .width('100%')
      .height(52)
      .alignItems(VerticalAlign.Center)

      Row({ space: 8 }) {
        Text('测验记录')
          .fontSize(15)
          .fontColor(this.darkMode ? '#DDDDDD' : '#333333')
          .layoutWeight(1)
        Text('›')
          .fontSize(16)
          .fontColor('#999999')
          .width(24)
          .height(24)
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .height(52)
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        router.pushUrl({ url: Constant.ROUTE_QUIZ_RECORD }, router.RouterMode.Standard);
      })

      Row({ space: 8 }) {
        Text('错题本')
          .fontSize(15)
          .fontColor(this.darkMode ? '#DDDDDD' : '#333333')
          .layoutWeight(1)
        Text('›')
          .fontSize(16)
          .fontColor('#999999')
          .width(24)
          .height(24)
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .height(52)
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        router.pushUrl({ url: Constant.ROUTE_WRONG_BOOK }, router.RouterMode.Standard);
      })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .borderRadius(14)
  }

  @Builder
  DataBuilder() {
    Column({ space: 12 }) {
      Text('数据管理')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
        .width('100%')
      Text('清空后收藏、打卡、笔记、测验记录、错题与搜索历史将全部删除，预置诗词保留。需要二次确认后执行。')
        .fontSize(12)
        .fontColor('#999999')
        .lineHeight(19)
        .width('100%')
      Button(this.clearing ? '清空中…' : '清空全部数据')
        .fontSize(15)
        .height(44)
        .width('100%')
        .backgroundColor('#F44336')
        .enabled(!this.clearing)
        .onClick(() => {
          this.clearAllData();
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .borderRadius(14)
  }
}
