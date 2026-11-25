import { relationalStore } from '@kit.ArkData';
import { DatabaseHelper } from './DatabaseHelper';
import { QuizRecord } from '../entity/QuizRecord';
import { Poem } from '../entity/Poem';
import { Constant } from '../common/Constant';
import { IdUtil } from '../common/IdUtil';
import { Logger } from '../common/Logger';

const TAG: string = 'QuizModel';

export class QuizStats {
  avgRate: number = 0;
  maxScore: number = 0;
  maxTotal: number = 0;
  count: number = 0;
}

export class QuizRecordDetail {
  questionsJson: string = '';
  answersJson: string = '';
}

export class QuizModel {
  private static getStore(): relationalStore.RdbStore {
    const s: relationalStore.RdbStore | null = DatabaseHelper.getInstance().getStore();
    if (s === null) {
      throw new Error('RDB not initialized');
    }
    return s;
  }

  static async saveRecord(score: number, total: number,
    questionsJson: string = '', answersJson: string = ''): Promise<number> {
    const store: relationalStore.RdbStore = QuizModel.getStore();
    const values: relationalStore.ValuesBucket = {
      'score': score,
      'total': total,
      'created_at': Date.now()
    };
    const recordId: number = await store.insert(Constant.TABLE_QUIZ_RECORD, values);
    if (recordId > 0 && questionsJson.length > 0) {
      const detail: relationalStore.ValuesBucket = {
        'record_id': recordId,
        'questions_json': questionsJson,
        'answers_json': answersJson
      };
      try {
        await store.insert(Constant.TABLE_QUIZ_RECORD_DETAIL, detail);
      } catch (e) {
        Logger.error(TAG, `save record detail failed: ${JSON.stringify(e)}`);
      }
    }
    return recordId;
  }

  static async getRecordDetail(recordId: number): Promise<QuizRecordDetail | null> {
    const rs: relationalStore.ResultSet = await QuizModel.getStore().querySql(
      'SELECT questions_json, answers_json FROM quiz_record_detail WHERE record_id = ?', [`${recordId}`]);
    let detail: QuizRecordDetail | null = null;
    if (rs.goToFirstRow()) {
      detail = new QuizRecordDetail();
      detail.questionsJson = rs.getString(rs.getColumnIndex('questions_json'));
      detail.answersJson = rs.getString(rs.getColumnIndex('answers_json'));
    }
    rs.close();
    return detail;
  }

  static async listRecords(): Promise<QuizRecord[]> {
    const rs: relationalStore.ResultSet = await QuizModel.getStore().querySql(
      'SELECT id, score, total, created_at FROM quiz_record ORDER BY created_at DESC');
    const out: QuizRecord[] = [];
    while (rs.goToNextRow()) {
      out.push(QuizModel.readRecord(rs));
    }
    rs.close();
    return out;
  }

  static async getRecord(id: number): Promise<QuizRecord | null> {
    const rs: relationalStore.ResultSet = await QuizModel.getStore().querySql(
      'SELECT id, score, total, created_at FROM quiz_record WHERE id = ?', [`${id}`]);
    let rec: QuizRecord | null = null;
    if (rs.goToFirstRow()) {
      rec = QuizModel.readRecord(rs);
    }
    rs.close();
    return rec;
  }

  static async removeRecord(id: number): Promise<void> {
    await QuizModel.getStore().executeSql(
      'DELETE FROM quiz_record_detail WHERE record_id = ?', [`${id}`]);
    await QuizModel.getStore().executeSql(
      'DELETE FROM quiz_record WHERE id = ?', [`${id}`]);
  }

  static async clearRecords(): Promise<void> {
    await QuizModel.getStore().executeSql('DELETE FROM quiz_record_detail');
    await QuizModel.getStore().executeSql('DELETE FROM quiz_record');
  }

  static async getStats(): Promise<QuizStats> {
    const stats: QuizStats = new QuizStats();
    const sql: string =
      'SELECT AVG(score * 1.0 / total) AS avg_rate, MAX(score * 1.0 / total) AS max_rate, MAX(score) AS max_score, MAX(total) AS max_total, COUNT(*) AS cnt FROM quiz_record';
    const rs: relationalStore.ResultSet = await QuizModel.getStore().querySql(sql);
    if (rs.goToFirstRow()) {
      const avgIdx: number = rs.getColumnIndex('avg_rate');
      if (!rs.isColumnNull(avgIdx)) {
        stats.avgRate = rs.getDouble(avgIdx);
      }
      const maxRateIdx: number = rs.getColumnIndex('max_rate');
      if (!rs.isColumnNull(maxRateIdx)) {
        const maxRate: number = rs.getDouble(maxRateIdx);
        stats.maxScore = Math.round(maxRate * 100);
      }
      const maxScoreIdx: number = rs.getColumnIndex('max_score');
      if (!rs.isColumnNull(maxScoreIdx)) {
        const rawMaxScore: number = rs.getLong(maxScoreIdx);
        if (stats.maxScore === 0 && rawMaxScore > 0) {
          stats.maxScore = rawMaxScore;
        }
      }
      const maxTotalIdx: number = rs.getColumnIndex('max_total');
      if (!rs.isColumnNull(maxTotalIdx)) {
        stats.maxTotal = rs.getLong(maxTotalIdx);
      }
      stats.count = rs.getLong(rs.getColumnIndex('cnt'));
    }
    rs.close();
    if (stats.maxTotal > 0 && stats.maxScore > stats.maxTotal) {
      stats.maxTotal = stats.maxScore;
    }
    return stats;
  }

  static buildFillBlankQuestion(poem: Poem): QuizQuestion | null {
    const lines: string[] = poem.content.split('\n').filter((s: string) => s.trim().length > 0);
    if (lines.length === 0) {
      return null;
    }
    const line: string = lines[Math.floor(Math.random() * lines.length)];
    const clauses: string[] = line.split(/[，,。！？、]/).filter((s: string) => s.trim().length >= 2);
    if (clauses.length === 0) {
      return null;
    }
    const blank: string = clauses[Math.floor(Math.random() * clauses.length)].trim();
    const q: QuizQuestion = new QuizQuestion();
    q.poemId = poem.id;
    q.type = Constant.QUESTION_TYPE_FILL;
    q.question = `「${poem.title}」（${poem.author}）中，哪一句是：${line.replace(blank, '____')}`;
    q.correctAnswer = blank;
    q.options = [blank];
    return q;
  }

  static buildAuthorQuestion(poem: Poem): QuizQuestion {
    const q: QuizQuestion = new QuizQuestion();
    q.poemId = poem.id;
    q.type = Constant.QUESTION_TYPE_AUTHOR;
    const firstLine: string = poem.content.split('\n')[0];
    q.question = `「${firstLine}」的作者是？`;
    q.correctAnswer = poem.author;
    q.options = [poem.author];
    return q;
  }

  static buildDynastyQuestion(poem: Poem): QuizQuestion {
    const q: QuizQuestion = new QuizQuestion();
    q.poemId = poem.id;
    q.type = Constant.QUESTION_TYPE_DYNASTY;
    q.question = `「${poem.title}」（${poem.author}）出自哪个朝代？`;
    q.correctAnswer = poem.dynasty;
    q.options = [poem.dynasty];
    return q;
  }

  private static readRecord(rs: relationalStore.ResultSet): QuizRecord {
    const r: QuizRecord = new QuizRecord();
    r.id = rs.getLong(rs.getColumnIndex('id'));
    r.score = rs.getLong(rs.getColumnIndex('score'));
    r.total = rs.getLong(rs.getColumnIndex('total'));
    r.createdAt = rs.getLong(rs.getColumnIndex('created_at'));
    return r;
  }

  static newQuestionId(): number {
    return IdUtil.generate();
  }
}

export class QuizQuestion {
  id: number = 0;
  poemId: number = 0;
  type: string = '';
  question: string = '';
  options: string[] = [];
  correctAnswer: string = '';
  userAnswer: string = '';
  correct: boolean = false;
}
