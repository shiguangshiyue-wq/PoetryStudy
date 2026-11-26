import { router } from '@kit.ArkUI';
import { Constant } from '../common/Constant';
import { QuizModel, QuizRecordDetail, QuizStats } from '../model/QuizModel';
import { QuizRecord } from '../entity/QuizRecord';
import { EmptyView } from '../components/EmptyView';
import { PageHeader } from '../components/PageHeader';
import { ErrorHandler } from '../common/ErrorHandler';
import { Theme } from '../common/Theme';
import { ToastUtil } from '../common/ToastUtil';

const TAG: string = 'QuizRecord';

@Entry
@Component
struct QuizRecordPage {
  @State records: QuizRecord[] = [];
  @State stats: QuizStats = new QuizStats();
  @State loading: boolean = true;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  async aboutToAppear(): Promise<void> {
    await this.load();
  }

  async load(): Promise<void> {
    this.loading = true;
    try {
      this.records = await QuizModel.listRecords();
      this.stats = await QuizModel.getStats();
    } catch (e) {
      ErrorHandler.handle(TAG, 'load', e, '加载测验记录失败');
    }
    this.loading = false;
  }

  async removeOne(id: number): Promise<void> {
    try {
      await QuizModel.removeRecord(id);
      await this.load();
    } catch (e) {
      ErrorHandler.handle(TAG, 'remove record', e, '删除测验记录失败');
    }
  }

  async clearAll(): Promise<void> {
    try {
      const idx: number = await ToastUtil.confirm('清空测验记录', '将清空全部测验记录，操作不可恢复。确定继续？', '确认清空');
      if (idx !== 1) {
        return;
      }
      await QuizModel.clearRecords();
      await this.load();
    } catch (e) {
      ErrorHandler.handle(TAG, 'clear records', e, '清空测验记录失败');
    }
  }

  async openRecord(item: QuizRecord): Promise<void> {
    try {
      const detail: QuizRecordDetail | null = await QuizModel.getRecordDetail(item.id);
      if (detail === null || detail.questionsJson.length === 0) {
        ToastUtil.show('该记录未保存题目详情', 1500);        return;
      }
      const params: Record<string, Object> = {};
      params['questionsJson'] = detail.questionsJson;
      params['answersJson'] = detail.answersJson;
      params['readonly'] = true;
      params['score'] = item.score;
      params['total'] = item.total;
      params['createdAt'] = item.createdAt;
      router.pushUrl({ url: Constant.ROUTE_QUIZ_REVIEW, params: params });
    } catch (e) {
      ErrorHandler.handle(TAG, 'open record', e, '打开记录失败，请稍后再试');
    }
  }

  private fmtTime(ts: number): string {
    const d: Date = new Date(ts);
    const m: string = d.getMonth() + 1 < 10 ? `0${d.getMonth() + 1}` : `${d.getMonth() + 1}`;
    const day: string = d.getDate() < 10 ? `0${d.getDate()}` : `${d.getDate()}`;
    const h: string = d.getHours() < 10 ? `0${d.getHours()}` : `${d.getHours()}`;
    const min: string = d.getMinutes() < 10 ? `0${d.getMinutes()}` : `${d.getMinutes()}`;
    return `${d.getFullYear()}-${m}-${day} ${h}:${min}`;
  }

  build() {
    Column({ space: 0 }) {
      PageHeader({
        title: $r('app.string.page_quiz_record'),
        rightText: $r('app.string.action_clear'),
        hasRight: this.records.length > 0,
        rightColor: '#F44336',
        onRight: () => {
          this.clearAll();
        }
      })

      if (this.loading) {
        Row() {
          LoadingProgress()
            .width(36)
            .height(36)
            .color('#5D4F92')
        }
        .width('100%')
        .padding({ top: 80 })
      } else if (this.records.length === 0) {
        EmptyView({
          title: '还没有测验记录',
          subtitle: '完成一次诗词测验后来这里看成绩吧',
          icon: '📊',
          actionText: '去测验',
          onAction: () => {
            router.pushUrl({ url: Constant.ROUTE_QUIZ_PAGE });
          }
        }).width('100%')
        .padding({ top: 80 })
      } else {
        Scroll() {
          Column({ space: 16 }) {
            this.StatsBuilder()

            Column({ space: 10 }) {
              Row({ space: 6 }) {
                Text('历史记录')
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
                Text('点击记录可查看当时作答的题目')
                  .fontSize(11)
                  .fontColor('#999999')
                  .layoutWeight(1)
                  .textAlign(TextAlign.End)
              }
              .width('100%')
              ForEach(this.records, (item: QuizRecord) => {
                this.RecordRow(item)
              }, (item: QuizRecord) => `rec_${item.id}`)
            }
            .width('100%')
          }
          .width('100%')
          .padding({ left: 14, right: 14, bottom: 12 })
        }
        .layoutWeight(1)
        .width('100%')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.pageBg(this.darkMode))
    
  }

  @Builder
  StatsBuilder() {
    Column({ space: 12 }) {
      Text('成绩统计')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
        .width('100%')
      Row({ space: 10 }) {
        this.Cell('平均分', `${Math.round(this.stats.avgRate * 100)}`)
        this.Cell('最高分', `${this.stats.maxScore}`)
        this.Cell('测验次数', `${this.stats.count}`)
      }
      .width('100%')
    }
    .width('100%')
  }

  @Builder
  Cell(label: string, value: string) {
    Column({ space: 6 }) {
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
  RecordRow(item: QuizRecord) {
    Row({ space: 12 }) {
      Column({ space: 4 }) {
        Text(`${item.score} / ${item.total}`)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
        Text(this.fmtTime(item.createdAt))
          .fontSize(12)
          .fontColor('#999999')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text(`${this.ratePercent(item.score, item.total)}%`)
        .fontSize(14)
        .fontColor(this.darkMode ? '#1E1E1E' : Color.White)
        .padding({ left: 10, right: 10, top: 4, bottom: 4 })
        .backgroundColor(this.rateColor(item.score, item.total))
        .borderRadius(12)

      Text('›')
        .fontSize(18)
        .fontColor('#BBBBBB')

      Text('删除')
        .fontSize(13)
        .fontColor('#F44336')
        .onClick(() => {
          this.removeOne(item.id);
        })
    }
    .width('100%')
    .padding(14)
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .borderRadius(12)
    .onClick(() => {
      this.openRecord(item);
    })
  }

  private ratePercent(score: number, total: number): number {
    if (total <= 0) {
      return 0;
    }
    return Math.round(score * 100 / total);
  }

  private rateColor(score: number, total: number): string {
    if (total <= 0) {
      return '#999999';
    }
    const rate: number = score / total;
    if (rate >= 0.8) {
      return '#4CAF50';
    }
    if (rate >= 0.6) {
      return '#FF9800';
    }
    return '#F44336';
  }
}