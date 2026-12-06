use App\Models\{StartListEntry, User, Level, Club};
use App\Actions\ChangeQueue\{CreatePendingChangeAction, RequestAthleteCorrectionAction};
use App\Actions\Judging\ResolveChairContextAction;
$host = User::find(1);
auth()->login($host);
$lc = StartListEntry::with('athlete.club')->find(3);
$next = Level::where('scheme', 'USA Gymnastics')->where('label', 'Level 6')->first();
$create = app(CreatePendingChangeAction::class);
$club = Club::where('name', 'Mountain View Aerials')->first();
$create->execute(3, 'new_athlete', ['source' => 'coach_roster_verify', 'requester_label' => 'Coach · '.$club->name, 'first_name' => 'Rowan', 'last_name' => 'Pell', 'gender' => 'F', 'birthdate' => '2012-04-18', 'club_id' => $club->id, 'events' => [['event' => 'tra', 'level_id' => $lc->level_id]]], $host);
$create->execute(3, 'level_change', ['source' => 'coach_roster_verify', 'requester_label' => 'Coach · '.$lc->athlete->club->name, 'start_list_entry_id' => $lc->id, 'old_level_id' => (int) $lc->level_id, 'new_level_id' => $next->id, 'event' => 'tra'], $host);
$fix = StartListEntry::with('athlete')->find(6);
$chair = null;
foreach (User::all() as $u) { if (app(ResolveChairContextAction::class)->isChair($fix, $u) && ! $u->hasRole('admin')) { $chair = $u; break; } }
if (! $chair) { echo "no chair\n"; return; }
$chair->forceFill(['name' => 'Diane Holloway'])->save();
$a = $fix->athlete;
app(RequestAthleteCorrectionAction::class)->execute($fix, $chair, ['birthdate' => '2011-03-09'], null, $a);
echo "ok chair={$chair->id} pending=", App\Models\PendingChange::where('status', 'pending')->count(), "\n";
