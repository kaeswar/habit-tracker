enum Mark {
  done(1),
  partial(0.5),
  missed(0);

  final double points;

  const Mark(this.points);
}
