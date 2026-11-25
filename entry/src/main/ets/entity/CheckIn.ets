export class CheckIn {
  id: number = 0;
  poemId: number = 0;
  checkDate: string = '';
}

export class CheckInWithPoem {
  id: number = 0;
  poemId: number = 0;
  checkDate: string = '';
  title: string = '';
  author: string = '';
}

export class CheckInStats {
  totalDays: number = 0;
  consecutiveDays: number = 0;
  monthCount: number = 0;
  minDate: string = '';
  maxDate: string = '';
}
