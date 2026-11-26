export class DateUtil {
  static readonly DAY_MS: number = 24 * 60 * 60 * 1000;

  static formatDate(ts: number = Date.now()): string {
    const d = new Date(ts);
    const y = d.getFullYear();
    const m = DateUtil.pad(d.getMonth() + 1);
    const day = DateUtil.pad(d.getDate());
    return `${y}-${m}-${day}`;
  }

  static formatDateTime(ts: number = Date.now()): string {
    const d = new Date(ts);
    return `${DateUtil.formatDate(ts)} ${DateUtil.pad(d.getHours())}:${DateUtil.pad(d.getMinutes())}:${DateUtil.pad(d.getSeconds())}`;
  }

  static today(): string {
    return DateUtil.formatDate(Date.now());
  }

  private static pad(n: number): string {
    return n < 10 ? `0${n}` : `${n}`;
  }

  static parseDate(dateStr: string): number {
    const parts = dateStr.split('-');
    if (parts.length !== 3) {
      return 0;
    }
    return new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2])).getTime();
  }

  static daysSinceEpoch(ts: number = Date.now()): number {
    return Math.floor(ts / DateUtil.DAY_MS);
  }

  static isSameDay(a: string, b: string): boolean {
    return a === b;
  }

  static addDays(dateStr: string, days: number): string {
    const t = DateUtil.parseDate(dateStr) + days * DateUtil.DAY_MS;
    return DateUtil.formatDate(t);
  }

  static calcConsecutiveDays(dates: string[]): number {
    if (dates.length === 0) {
      return 0;
    }
    const sorted: string[] = Array.from(new Set(dates)).sort().reverse();
    let count: number = 1;
    for (let i = 0; i < sorted.length - 1; i++) {
      const cur = DateUtil.parseDate(sorted[i]);
      const next = DateUtil.parseDate(sorted[i + 1]);
      const diff: number = Math.round((cur - next) / DateUtil.DAY_MS);
      if (diff === 1) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  // 当前"有效"连续天数：最后一次打卡必须是今天或昨天，否则已断签记 0
  static currentStreak(dates: string[]): number {
    if (dates.length === 0) {
      return 0;
    }
    const sorted: string[] = Array.from(new Set(dates)).sort().reverse();
    const gap: number = Math.round(
      (DateUtil.parseDate(DateUtil.today()) - DateUtil.parseDate(sorted[0])) / DateUtil.DAY_MS);
    if (gap > 1) {
      return 0;
    }
    return DateUtil.calcConsecutiveDays(dates);
  }

  static countInMonth(dates: string[], year: number, month: number): number {
    const prefix: string = `${year}-${DateUtil.pad(month)}`;
    let n: number = 0;
    for (const d of dates) {
      if (d.startsWith(prefix)) {
        n++;
      }
    }
    return n;
  }

  static daysInMonth(year: number, month: number): number {
    return new Date(year, month, 0).getDate();
  }

  static firstWeekday(year: number, month: number): number {
    return new Date(year, month - 1, 1).getDay();
  }

  static monthCalendar(year: number, month: number): number[] {
    const days: number = DateUtil.daysInMonth(year, month);
    const lead: number = DateUtil.firstWeekday(year, month);
    const cells: number[] = [];
    for (let i = 0; i < lead; i++) {
      cells.push(0);
    }
    for (let d = 1; d <= days; d++) {
      cells.push(d);
    }
    return cells;
  }
}
