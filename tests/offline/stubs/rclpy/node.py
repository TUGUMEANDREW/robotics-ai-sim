REG={'pubs':{}, 'subs':{}, 'timers':[], 'graph':{}}
class _Pub:
    def __init__(s,t,topic): s.t=t; s.topic=topic; s.msgs=[]
    def publish(s,m):
        assert isinstance(m,s.t), f'wrong type on {s.topic}: {type(m).__name__} vs {s.t.__name__}'
        s.msgs.append(m)
        for t,cb in REG['subs'].get(s.topic,[]):
            assert t is type(m), f'type mismatch on {s.topic}: pub {type(m).__name__}, sub {t.__name__}'
            cb(m)
class _Clock:
    def now(s):
        class T:
            def to_msg(self): return 0
        return T()
class _Log:
    def info(s,m): pass
    def warning(s,m): print('WARN', m)
def _tname(t):
    pkg={'Twist':'geometry_msgs','TwistStamped':'geometry_msgs','Odometry':'nav_msgs','LaserScan':'sensor_msgs'}[t.__name__]
    return f'{pkg}/msg/{t.__name__}'
class Node:
    def __init__(s,name): s._name=name
    def create_publisher(s,t,topic,q):
        p=_Pub(t,topic); REG['pubs'][topic]=p; REG['graph'].setdefault(topic,set()).add(_tname(t)); return p
    def create_subscription(s,t,topic,cb,q):
        REG['subs'].setdefault(topic,[]).append((t,cb)); REG['graph'].setdefault(topic,set()).add(_tname(t))
    def create_timer(s,period,cb): REG['timers'].append((period,cb))
    def get_clock(s): return _Clock()
    def get_logger(s): return _Log()
    def get_topic_names_and_types(s): return [(k,sorted(v)) for k,v in REG['graph'].items()]
    def destroy_node(s): pass
