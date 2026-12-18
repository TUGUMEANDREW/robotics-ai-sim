class V:
    def __init__(s): s.x=0.0; s.y=0.0; s.z=0.0
class Twist:
    def __init__(s): s.linear=V(); s.angular=V()
class H:
    def __init__(s): s.stamp=None; s.frame_id=''
class TwistStamped:
    def __init__(s): s.header=H(); s.twist=Twist()
