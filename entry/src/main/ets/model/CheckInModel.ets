import { relationalStore } from '@kit.ArkData';
import { DatabaseHelper } from './DatabaseHelper';
import { CheckInWithPoem, CheckInStats } from '../entity/CheckIn';
import { Constant } from '../common/Constant';
import { DateUtil } from '../common/DateUtil';

export class CheckInModel {
  private static getStore(): relationalStore.RdbStore {
    const s: relationalStore.RdbStore | null = DatabaseHelper.getInstance().getStore();
    if (s === null) {
      throw new Error('RDB not initialized');
    }
    return s;
  }

  static async checkIn(poemId: number, dateStr?: string): Promise<boolean> {
    const date: string = dateStr !== undefined && dateStr.length > 0 ? dateStr : DateUtil.today();
    try {
      const values: relationalStore.ValuesBucket = {
        'poem_id': poemId,
        'check_date': date
      };
      await CheckInModel.getStore().insert(Constant.TABLE_CHECKIN, values);
      return true;
    } catch (e) {
      // 只有"当天已有记录"才是 false；其它异常（磁盘/外键等）继续抛出，
      // 否则真实入库失败会被误报成"今天已经打过卡了"且打卡数据丢失
      if (await CheckInModel.isCheckedIn(date)) {
        return false;
      }
      throw e instanceof Error ? e : new Error(JSON.stringify(e));
    }
  }

  static async isCheckedIn(dateStr?: string): Promise<boolean> {
    const date: string = dateStr !== undefined && dateStr.length > 0 ? dateStr : DateUtil.today();
    const rs: relationalStore.ResultSet = await CheckInModel.getStore().querySql(
      'SELECT id FROM checkin WHERE check_date = ?', [date]);
    const exists: boolean = rs.goToFirstRow();
    rs.close();
    return exists;
  }

  static async getCheckInPoemId(dateStr?: string): Promise<number> {
    const date: string = dateStr !== undefined && dateStr.length > 0 ? dateStr : DateUtil.today();
    const rs: relationalStore.ResultSet = await CheckInModel.getStore().querySql(
      'SELECT poem_id FROM checkin WHERE check_date = ?', [date]);
    let poemId: number = 0;
    if (rs.goToFirstRow()) {
      poemId = rs.getLong(rs.getColumnIndex('poem_id'));
    }
    rs.close();
    return poemId;
  }

  static async listAllDates(): Promise<string[]> {
    const rs: relationalStore.ResultSet = await CheckInModel.getStore().querySql(
      'SELECT check_date FROM checkin ORDER BY check_date');
    const out: string[] = [];
    while (rs.goToNextRow()) {
      out.push(rs.getString(rs.getColumnIndex('check_date')));
    }
    rs.close();
    return out;
  }

  static async listByMonth(year: number, month: number): Promise<CheckInWithPoem[]> {
    const prefix: string = `${year}-${month < 10 ? `0${month}` : `${month}`}`;
    const sql: string = `SELECT c.id, c.poem_id, c.check_date, p.title, p.author
      FROM checkin c JOIN poem p ON c.poem_id = p.id WHERE c.check_date LIKE ? ORDER BY c.check_date`;
    const rs: relationalStore.ResultSet = await CheckInModel.getStore().querySql(sql, [`${prefix}%`]);
    const out: CheckInWithPoem[] = [];
    while (rs.goToNextRow()) {
      const item: CheckInWithPoem = new CheckInWithPoem();
      item.id = rs.getLong(rs.getColumnIndex('id'));
      item.poemId = rs.getLong(rs.getColumnIndex('poem_id'));
      item.checkDate = rs.getString(rs.getColumnIndex('check_date'));
      item.title = rs.getString(rs.getColumnIndex('title'));
      item.author = rs.getString(rs.getColumnIndex('author'));
      out.push(item);
    }
    rs.close();
    return out;
  }

  static async getStats(year: number, month: number): Promise<CheckInStats> {
    const stats: CheckInStats = new CheckInStats();
    const store: relationalStore.RdbStore = CheckInModel.getStore();

    const rs1: relationalStore.ResultSet = await store.querySql(
      'SELECT COUNT(DISTINCT check_date) AS total, MIN(check_date) AS min_d, MAX(check_date) AS max_d FROM checkin');
    if (rs1.goToFirstRow()) {
      stats.totalDays = rs1.getLong(0);
      if (!rs1.isColumnNull(1)) {
        stats.minDate = rs1.getString(1);
      }
      if (!rs1.isColumnNull(2)) {
        stats.maxDate = rs1.getString(2);
      }
    }
    rs1.close();

    const dates: string[] = await CheckInModel.listAllDates();
    stats.consecutiveDays = DateUtil.currentStreak(dates);
    stats.monthCount = DateUtil.countInMonth(dates, year, month);
    return stats;
  }
}
