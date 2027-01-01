/// Bytes the apps sent and received.
typedef Traffic = ({int up, int down});

extension TrafficTotal on Traffic {
  int get total => up + down;
}
