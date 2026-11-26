import { DateUtil } from '../common/DateUtil';
import { Constant } from '../common/Constant';

@Component
export struct CalendarCard {
  @Link selectedDate: string;
  @Link checkedDates: string[];
  @Link currentYear: number;
  @Link currentMonth: number;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;
  onDayClick: (dateStr: string) => void = () => {};
  onMonthChange: () => void = () => {};

  build() {
    Column({ space: 12 }) {
      Row({ space: 20 }) {
        Text('‹')
          .fontSize(20)
          .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          .width(32)
          .height(32)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            if (this.currentMonth <= 1) {
              this.currentMonth = 12;
              this.currentYear = this.currentYear - 1;
            } else {
              this.currentMonth = this.currentMonth - 1;
            }
            this.onMonthChange();
          })
        Text(`${this.currentYear} 年 ${this.currentMonth} 月`)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text('›')
          .fontSize(20)
          .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          .width(32)
          .height(32)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            if (this.currentMonth >= 12) {
              this.currentMonth = 1;
              this.currentYear = this.currentYear + 1;
            } else {
              this.currentMonth = this.currentMonth + 1;
            }
            this.onMonthChange();
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Row() {
        ForEach(['日', '一', '二', '三', '四', '五', '六'], (d: string) => {
          Text(d)
            .fontSize(12)
            .fontColor('#999999')
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
        }, (d: string) => `wd_${d}`)
      }
      .width('100%')

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(DateUtil.monthCalendar(this.currentYear, this.currentMonth),
          (cell: number, idx: number) => {
            if (cell === 0) {
              Column()
                .width('14.28%')
                .height(40)
            } else {
              this.DayCell(cell, idx)
            }
          },
          (cell: number, idx: number) => `cell_${this.currentYear}_${this.currentMonth}_${idx}`)
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .borderRadius(12)
  }

  @Builder
  DayCell(day: number, idx: number) {
    Column({ space: 2 }) {
      Text(`${day}`)
        .fontSize(14)
        .fontColor(this.dayTextColor(day))
      if (this.isChecked(day)) {
        Circle({ width: 5, height: 5 })
          .fill(this.darkMode ? '#B39DDB' : '#5D4F92')
      } else {
        Circle({ width: 5, height: 5 })
          .fill(Color.Transparent)
      }
    }
    .width('14.28%')
    .height(40)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      const m: string = this.currentMonth < 10 ? `0${this.currentMonth}` : `${this.currentMonth}`;
      const d: string = day < 10 ? `0${day}` : `${day}`;
      const dateStr: string = `${this.currentYear}-${m}-${d}`;
      this.selectedDate = dateStr;
      this.onDayClick(dateStr);
    })
  }

  private isChecked(day: number): boolean {
    const m: string = this.currentMonth < 10 ? `0${this.currentMonth}` : `${this.currentMonth}`;
    const d: string = day < 10 ? `0${day}` : `${day}`;
    const dateStr: string = `${this.currentYear}-${m}-${d}`;
    return this.checkedDates.indexOf(dateStr) >= 0;
  }

  private isSelected(day: number): boolean {
    const m: string = this.currentMonth < 10 ? `0${this.currentMonth}` : `${this.currentMonth}`;
    const d: string = day < 10 ? `0${day}` : `${day}`;
    return this.selectedDate === `${this.currentYear}-${m}-${d}`;
  }

  private dayTextColor(day: number): string {
    if (this.isChecked(day)) {
      return this.darkMode ? '#B39DDB' : '#5D4F92';
    }
    if (this.isSelected(day)) {
      return this.darkMode ? '#FFFFFF' : '#1A1A1A';
    }
    return this.darkMode ? '#AAAAAA' : '#666666';
  }
}
