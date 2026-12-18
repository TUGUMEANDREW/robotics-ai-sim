class _O:
    pass
class Odometry:
    def __init__(s):
        from geometry_msgs.msg import Twist, H
        s.header=H(); s.child_frame_id=''
        s.pose=_O(); s.pose.pose=_O(); s.pose.pose.position=_O(); s.pose.pose.orientation=_O()
        s.twist=_O(); s.twist.twist=Twist()
