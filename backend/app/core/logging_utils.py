import logging, time, functools, json, uuid

logger = logging.getLogger("app")

class RequestContextFilter(logging.Filter):
    def filter(self, record):
        if not hasattr(record, 'request_id'):
            record.request_id = 'n/a'
        return True

logger.addFilter(RequestContextFilter())

class JsonLogAdapter(logging.LoggerAdapter):
    def process(self, msg, kwargs):
        base = {
            'request_id': self.extra.get('request_id', 'n/a'),
        }
        if isinstance(msg, dict):
            base.update(msg)
            msg = json.dumps(base)
        else:
            base['message'] = msg
            msg = json.dumps(base)
        return msg, kwargs

def with_timing(operation: str):
    def decorator(fn):
        @functools.wraps(fn)
        def wrapper(*args, **kwargs):
            start = time.time()
            req_id = str(uuid.uuid4())
            adapter = JsonLogAdapter(logger, {'request_id': req_id})
            adapter.info({'event': 'start', 'op': operation})
            try:
                result = fn(*args, **kwargs)
                duration_ms = (time.time() - start) * 1000.0
                adapter.info({'event': 'end', 'op': operation, 'duration_ms': round(duration_ms,2)})
                return result
            except Exception as e:
                duration_ms = (time.time() - start) * 1000.0
                adapter.error({'event': 'error', 'op': operation, 'duration_ms': round(duration_ms,2), 'error': str(e)})
                raise
        return wrapper
    return decorator
