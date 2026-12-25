# WhatsApp login OTP: server change

For the Laravel backend (`App\Http\Controllers\Api\UserController`).
No app or database schema change is needed. Never put the API key or secret in the app or in git.

## 1. `.env`

```
LIVINGCONNECT_API_KEY=<your key>
LIVINGCONNECT_API_SECRET=<your secret>
```

## 2. `config/services.php`

```php
'livingconnect' => [
    'url' => 'https://app.livingconnect.in/api/v1/messaging/send/',
    'key' => env('LIVINGCONNECT_API_KEY'),
    'secret' => env('LIVINGCONNECT_API_SECRET'),
    'otp_template' => 'login_otp',
],
```

Then run `php artisan config:clear` (or `config:cache` if you cache config).

## 3. `UserController.php`

Add to the imports:

```php
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\RateLimiter;
```

Replace the whole `sendOtp` method:

```php
public function sendOtp(Request $request)
{
    $request->validate(['phone' => 'required|digits:10']);
    $phone = $request->input('phone');

    // At most 3 codes per number and 20 per IP address every 10 minutes.
    $phoneLimit = "otp-send:$phone";
    $ipLimit = 'otp-send-ip:' . $request->ip();
    if (RateLimiter::tooManyAttempts($phoneLimit, 3) || RateLimiter::tooManyAttempts($ipLimit, 20)) {
        return response()->json(['status' => '0', 'message' => 'Too many requests. Please try again later.']);
    }
    RateLimiter::hit($phoneLimit, 600);
    RateLimiter::hit($ipLimit, 600);

    $user = User::where('user_phone', $phone)->first();
    if (!$user) {
        return response()->json(['status' => '0', 'message' => 'User not found']);
    }

    $otp = (string) random_int(100000, 999999);
    $user->otp_value = $otp;
    $user->save();
    Cache::put("otp-valid:$phone", true, now()->addMinutes(5));
    RateLimiter::clear("otp-verify:$phone");

    try {
        $response = Http::timeout(40)->withHeaders([
            'X-Api-Key' => config('services.livingconnect.key'),
            'X-Api-Secret' => config('services.livingconnect.secret'),
        ])->post(config('services.livingconnect.url'), [
            'template_name' => config('services.livingconnect.otp_template'),
            'to' => "+91{$phone}",
            'parameters' => [$otp],
        ]);

        if ($response->successful() && $response->json('success') !== false) {
            return response()->json(['status' => '1', 'message' => 'OTP sent on WhatsApp']);
        }
        Log::error('WhatsApp OTP rejected', ['http_status' => $response->status(), 'body' => $response->body()]);
    } catch (\Exception $e) {
        Log::error('WhatsApp OTP failed', ['error' => $e->getMessage()]);
    }

    return response()->json(['status' => '0', 'message' => 'Could not send OTP. Please try again.']);
}
```

In `verifyOtpp`, replace everything from `// Check expiry` up to and including
`$user->otp_value = null;` with the following. Keep the rest of the method as it is.

```php
$attempts = "otp-verify:$phone";
if (RateLimiter::tooManyAttempts($attempts, 5)) {
    return response()->json(['status' => '0', 'message' => 'Too many wrong attempts. Please request a new OTP.']);
}
if (!$user || !$user->otp_value || !Cache::has("otp-valid:$phone")) {
    return response()->json(['status' => '0', 'message' => 'OTP expired. Please request a new one.']);
}
RateLimiter::hit($attempts, 600);

if (hash_equals((string) $user->otp_value, (string) $otp)) {
Cache::forget("otp-valid:$phone");
$user->otp_value = null;
```

## 4. Test

```
curl -X POST https://app.khetse.co/api/sendOtp -H 'Accept: application/json' -F phone=<registered 10-digit number>
```

Expected: `{"status":"1","message":"OTP sent on WhatsApp"}`, and a message on WhatsApp.
If it fails, the provider's reply is in `storage/logs/laravel.log`.
