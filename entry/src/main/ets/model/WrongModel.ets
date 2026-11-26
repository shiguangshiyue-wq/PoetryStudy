import { relationalStore } from '@kit.ArkData';
import { DatabaseHelper } from './DatabaseHelper';
import { WrongQuestion } from '../entity/WrongQuestion';
import { Constant } from '../common/Constant';

export class WrongModel {
  private static getStore(): relationalStore.RdbStore {
    const s: relationalStore.RdbStore | null = DatabaseHelper.getInstance().getStore();
    if (s === null) {
      throw new Error('RDB not initialized');
    }
    return s;
  }

  static async add(q: WrongQuestion): Promise<number> {
    const store: relationalStore.RdbStore = WrongModel.getStore();
    const values: relationalStore.ValuesBucket = {
      'poem_id': q.poemId,
      'question_type': q.questionType,
      'question': q.question,
      'user_answer': q.userAnswer,
      'correct_answer': q.correctAnswer,
      'mastered': q.mastered ? 1 : 0,
      'created_at': q.createdAt > 0 ? q.createdAt : Date.now()
    };
    // 同一道题只保留一条：命中已有记录就刷新作答并把 mastered 重置为 0，
    // 避免重复答题 / 重试交卷时错题本出现重复条目
    const rs: relationalStore.ResultSet = await store.querySql(
      'SELECT id FROM wrong_question WHERE poem_id = ? AND question_type = ? AND question = ?',
      [`${q.poemId}`, q.questionType, q.question]);
    let existingId: number = -1;
    if (rs.goToFirstRow()) {
      existingId = rs.getLong(0);
    }
    rs.close();
    if (existingId > 0) {
      const predicates: relationalStore.RdbPredicates =
        new relationalStore.RdbPredicates(Constant.TABLE_WRONG_QUESTION);
      predicates.equalTo('id', `${existingId}`);
      await store.update(values, predicates);
      return existingId;
    }
    return await store.insert(Constant.TABLE_WRONG_QUESTION, values);
  }

  static async update(id: number, mastered: boolean): Promise<void> {
    const values: relationalStore.ValuesBucket = {
      'mastered': mastered ? 1 : 0
    };
    const predicates: relationalStore.RdbPredicates =
      new relationalStore.RdbPredicates(Constant.TABLE_WRONG_QUESTION);
    predicates.equalTo('id', `${id}`);
    await WrongModel.getStore().update(values, predicates);
  }

  static async remove(id: number): Promise<void> {
    await WrongModel.getStore().executeSql(
      'DELETE FROM wrong_question WHERE id = ?', [`${id}`]);
  }

  static async clearAll(): Promise<void> {
    await WrongModel.getStore().executeSql('DELETE FROM wrong_question');
  }

  static async listAll(filterMastered: boolean = false): Promise<WrongQuestion[]> {
    let sql: string = `SELECT w.id, w.poem_id, w.question_type, w.question, w.user_answer,
      w.correct_answer, w.mastered, w.created_at FROM wrong_question w`;
    if (filterMastered) {
      sql += ' WHERE w.mastered = 0';
    }
    sql += ' ORDER BY w.created_at DESC';
    const rs: relationalStore.ResultSet = await WrongModel.getStore().querySql(sql);
    return WrongModel.readList(rs);
  }

  static async listUnmastered(): Promise<WrongQuestion[]> {
    const rs: relationalStore.ResultSet = await WrongModel.getStore().querySql(
      `SELECT id, poem_id, question_type, question, user_answer, correct_answer, mastered, created_at
       FROM wrong_question WHERE mastered = 0 ORDER BY created_at DESC`);
    return WrongModel.readList(rs);
  }

  static async getById(id: number): Promise<WrongQuestion | null> {
    const rs: relationalStore.ResultSet = await WrongModel.getStore().querySql(
      'SELECT id, poem_id, question_type, question, user_answer, correct_answer, mastered, created_at FROM wrong_question WHERE id = ?',
      [`${id}`]);
    let w: WrongQuestion | null = null;
    if (rs.goToFirstRow()) {
      w = WrongModel.readOne(rs);
    }
    rs.close();
    return w;
  }

  static async countUnmastered(): Promise<number> {
    const rs: relationalStore.ResultSet = await WrongModel.getStore().querySql(
      'SELECT COUNT(*) AS c FROM wrong_question WHERE mastered = 0');
    let n: number = 0;
    if (rs.goToFirstRow()) {
      n = rs.getLong(rs.getColumnIndex('c'));
    }
    rs.close();
    return n;
  }

  private static readList(rs: relationalStore.ResultSet): WrongQuestion[] {
    const out: WrongQuestion[] = [];
    while (rs.goToNextRow()) {
      out.push(WrongModel.readOne(rs));
    }
    rs.close();
    return out;
  }

  private static readOne(rs: relationalStore.ResultSet): WrongQuestion {
    const w: WrongQuestion = new WrongQuestion();
    w.id = rs.getLong(rs.getColumnIndex('id'));
    w.poemId = rs.getLong(rs.getColumnIndex('poem_id'));
    w.questionType = rs.getString(rs.getColumnIndex('question_type'));
    w.question = rs.getString(rs.getColumnIndex('question'));
    w.userAnswer = rs.getString(rs.getColumnIndex('user_answer'));
    w.correctAnswer = rs.getString(rs.getColumnIndex('correct_answer'));
    w.mastered = rs.getLong(rs.getColumnIndex('mastered')) === 1;
    w.createdAt = rs.getLong(rs.getColumnIndex('created_at'));
    return w;
  }
}
