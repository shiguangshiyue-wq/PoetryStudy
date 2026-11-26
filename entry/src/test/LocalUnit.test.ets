import { describe, it, expect } from '@ohos/hypium';
import { DateUtil } from '../main/ets/common/DateUtil';
import { SqlUtil } from '../main/ets/common/SqlUtil';
import { QuizModel } from '../main/ets/model/QuizModel';
import { Constant } from '../main/ets/common/Constant';
import { Poem } from '../main/ets/entity/Poem';

export default function localUnitTest() {
  describe('dateUtil', () => {
    it('formatsDate', 0, () => {
      const ts: number = new Date(2024, 0, 5, 8, 9, 10).getTime();
      expect(DateUtil.formatDate(ts)).assertEqual('2024-01-05');
      expect(DateUtil.formatDateTime(ts)).assertEqual('2024-01-05 08:09:10');
    });

    it('handlesLeapDay', 0, () => {
      expect(DateUtil.daysInMonth(2024, 2)).assertEqual(29);
      expect(DateUtil.addDays('2024-02-28', 1)).assertEqual('2024-02-29');
    });

    it('countsConsecutiveDays', 0, () => {
      const dates: string[] = ['2024-01-01', '2024-01-03', '2024-01-02', '2024-01-02'];
      expect(DateUtil.calcConsecutiveDays(dates)).assertEqual(3);
    });
  });

  describe('sqlUtil', () => {
    it('escapesLikeWildcards', 0, () => {
      expect(SqlUtil.escapeLike('100%_\\')).assertEqual('100\\%\\_\\\\');
    });
  });

  describe('quizModel', () => {
    const poem: Poem = new Poem();
    poem.id = 1;
    poem.title = '静夜思';
    poem.author = '李白';
    poem.dynasty = '唐';
    poem.content = '床前明月光，疑是地上霜。\n举头望明月，低头思故乡。';

    it('buildsAuthorQuestion', 0, () => {
      const q = QuizModel.buildAuthorQuestion(poem);
      expect(q.type).assertEqual(Constant.QUESTION_TYPE_AUTHOR);
      expect(q.correctAnswer).assertEqual('李白');
      expect(q.poemId).assertEqual(1);
    });

    it('buildsDynastyQuestion', 0, () => {
      const q = QuizModel.buildDynastyQuestion(poem);
      expect(q.type).assertEqual(Constant.QUESTION_TYPE_DYNASTY);
      expect(q.correctAnswer).assertEqual('唐');
    });

    it('buildsFillBlankQuestion', 0, () => {
      const q = QuizModel.buildFillBlankQuestion(poem);
      expect(q !== null).assertTrue();
      if (q !== null) {
        expect(q.type).assertEqual(Constant.QUESTION_TYPE_FILL);
        expect(q.correctAnswer.length > 0).assertTrue();
      }
    });
  });
}
