<?php
// Doc-sync fixture: after `demo:reset --stage=build`, move the last athlete of one
// division into another flight of the same session, so Meet Builder flags a split.
// Run: php artisan tinker --execute "require '<docs-repo>/.doc-sync/fixtures/make-split-division.php';"
use App\Models\Flight;
use App\Models\Meet;
use App\Models\StartListEntry;

$meet = Meet::query()->latest('id')->first();
$entries = StartListEntry::query()->where('meet_id', $meet->id)->whereNotNull('flight_id')->whereNotNull('result_category_id')->where('event', 'tra')->get();
foreach ($entries->groupBy(fn ($e) => $e->flight_id.'|'.$e->result_category_id) as $group) {
    if ($group->count() < 3) {
        continue;
    }
    $entry = $group->sortBy('order')->last();
    $from = Flight::find($entry->flight_id);
    $to = Flight::query()->where('session_id', $from->session_id)->where('type', $from->type)->whereKeyNot($from->id)->orderBy('starts_at')->first();
    if ($to === null) {
        continue;
    }
    $entry->forceFill(['flight_id' => $to->id, 'order' => 99])->saveQuietly();
    echo "moved entry {$entry->id} from flight {$from->code} to {$to->code}\n";
    break;
}
