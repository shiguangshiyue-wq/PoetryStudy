export class Collect {
  id: number = 0;
  poemId: number = 0;
  createdAt: number = 0;
}

export class CollectWithPoem {
  id: number = 0;
  poemId: number = 0;
  createdAt: number = 0;
  title: string = '';
  author: string = '';
  dynasty: string = '';
  content: string = '';
}
