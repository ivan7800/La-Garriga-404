"""Compare identical scripted workloads, with the control using the old layout.
No FPS threshold for physical devices is inferred from this software renderer.
"""
import json
import statistics
import sys
from pathlib import Path

root = Path(sys.argv[1])
result = {}
for mode in ('flat', 'live'):
    control = json.loads((root / f'benchmark-{mode}-control.json').read_text())
    candidate = json.loads((root / f'benchmark-{mode}-candidate.json').read_text())
    assert control['unbatched'] and not candidate['unbatched']
    assert control['live'] == candidate['live'] == (mode == 'live')
    for key in ('gpu', 'renderer', 'quality', 'resolution', 'scale_3d'):
        assert control[key] == candidate[key], (mode, key)
    rows = []
    for before, after in zip(control['stages'], candidate['stages'], strict=True):
        assert before['stage'] == after['stage']
        assert all(r['seconds'] >= 6 and r['frames'] > 0 and r['max_draws'] > 0 and r['max_primitives'] > 0 for r in (before, after))
        rows.append({
            'stage': before['stage'],
            'fps_control': before['avg_fps'], 'fps_candidate': after['avg_fps'],
            'p95_control_ms': before['p95_ms'], 'p95_candidate_ms': after['p95_ms'],
            'primitives_control': before['max_primitives'], 'primitives_candidate': after['max_primitives'],
            'draws_control': before['max_draws'], 'draws_candidate': after['max_draws'],
        })
    assert len(rows) == 5
    primitive_ratio = statistics.median(r['primitives_candidate'] / r['primitives_control'] for r in rows)
    fps_ratio = statistics.median(r['fps_candidate'] / r['fps_control'] for r in rows)
    result[mode] = {
        'gpu': candidate['gpu'], 'resolution': candidate['resolution'],
        'internal_control': control['live_resolution'], 'internal_candidate': candidate['live_resolution'],
        'median_primitives_ratio': primitive_ratio, 'median_fps_ratio': fps_ratio, 'stages': rows,
    }
    # The control and candidate are paired but short. Require a measurable
    # reduction in submitted geometry, and flag material FPS regressions.
    assert primitive_ratio < 1.0, (mode, 'geometry did not improve', primitive_ratio)
    assert fps_ratio >= 0.80, (mode, 'investigate FPS regression', fps_ratio)
    print(f'LG404_COMPARE_RESULT {mode} primitive_ratio={primitive_ratio:.3f} fps_ratio={fps_ratio:.3f}')
(root / 'benchmark-comparison.json').write_text(json.dumps(result, indent=2))
