"""Stand-in for rclpy (offline tests only). It has no network and no real time."""
_ok = True
def init(**kwargs): pass
def ok(): return _ok
def shutdown(): pass
def spin(node): pass
def spin_once(node, timeout_sec=None):
    import time; time._advance(timeout_sec or 0.1)
