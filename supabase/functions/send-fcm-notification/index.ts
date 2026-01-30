import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

// Supabase configuration - use environment variables
const SUPABASE_URL = Deno.env.get('SUPABASE_URL') ?? 'https://qdsmsowxrbuclaekebna.supabase.co'
// Service role key bypasses RLS - needed for server-side operations
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''

// Firebase Service Account credentials
const FIREBASE_PROJECT_ID = "style-on-4a75a";
const FIREBASE_CLIENT_EMAIL = "firebase-adminsdk-fbsvc@style-on-4a75a.iam.gserviceaccount.com";
const FIREBASE_PRIVATE_KEY = `-----BEGIN PRIVATE KEY-----
MIIEvAIBADANBgkqhkiG9w0BAQEFAASCBKYwggSiAgEAAoIBAQCQURx8mWdZRH9j
C0+U3DucP8KEhp3yNcgIp3zbdBRHHGOzHJvrRaXyrBYNp/PFN7fOilbsd/FvxsMD
1S3V0S5qJ43N3dOlTU3e5yp0AgZ/X1BT+lsdOtxW+L6t4hyQIHtr/Aqt2KudnCSP
3KsrHLArIiS/Rqz7PosFKdH4XzQpjeUyim+WmKCsbKmFVxY5iVFouIzFR77QW8Ll
Gz0RwtrT+UR5ABfW4GPfhVI1KdtZRBbjTd5AokmSGqXihdl9Kzgcer305ysSGPNm
1GY/oYowW7Gg4WBaBgMtfh3UNq/7FxtRX8b+a+nBhJEAugKuRJcjmbKPTlKd8eFL
q2cpggZXAgMBAAECggEAFDuK5t0K5DT6NwSK76/Am7NErhfBZQetN6ljk9C+Vwnf
4GiOY3msPk1p+hgl0Oxy1H4ImbZnHuiaxprIhkWBYFiTRN1oorAnzqxSA1mVV54h
QOTEiWCLK5ZMBUzB/GLRat43ERBjXwFZDuI9DRpEiIeM51QdREwMaXjnew693WVV
YCbeHYt0N2XFo3h0/qmbxAzqnyzU7qrL9qErqLe4DYybypLVzV7eKBgHYEWvLUoO
rYUU8lbAvGVobArgndqZRp2GFbNE7JJT4yl7srQXoB5yUUljPQujxb9MXM8EVaFU
K+DwF14KYY/xLN0MZjPG6mKJp0e15beUOvgBkvTKAQKBgQDIL13DTNckq2kG/EtG
twFKEuijYiqp9+Ahaq/owv44vvix9w0XI+IHKM/2wyeCTaDxj+inMJ0OOFLpyhD+
YOZGKbftI9iI0S2msoGdUcmf2ZqQYj5V5Gm/9mizV8dZQJlaAq9pEGT4FMXDvlN1
qPKVtahqW5cBjjiU+cvG3v6eFwKBgQC4jgi5F+TgVziLbj1kiu3TdwFSJbhT8KzR
eSlmFkfJuQmsf4kdco6XXXzd8c/857dRsczLaxVObqxLmjQV0vUPVlGsuoGwMHIH
kGX8aeSORolWTVtAquoko6lcxlfnCa+F3vxD15D7RUFYNviDypTYIgE34TSNpnli
F804yH9BwQKBgEnXHvDhMSK3j4AiI+orqvAV1XYeybn0UtpAri5fbsKjvrx2cn+s
nr0hUsSk67fmxo0UFi9FgUkzgXH3NRl/yLDsxolUhZTCA+LPSXwsJQEvlRHZC0FH
hbJnQ+uTX1cOuwI2p1lL0NKpZuFzHPnznbeXUE4bBrJuMXTSR1ZN/wF1AoGAK6Mp
3NoRfBojfJRsX8GZyk5xOYNBuldGBaGocEMEZmYiK29cdGIJ5TBtvezXSO1hIyfv
TIndV9ZDVvz3I9Hlr+KxHS5cS9SoobE67Bv9tsZm4skXsoq3IkKwYQdk8XQQ1I6N
B12JImCVus4EpOTZnOEteJD/ZB7gxJjsJWkC7gECgYBb6JgWINGa9jIOWdcFVL+B
dWW/aQvOfmeDnuXz7l/qTPi0HSgovd0+CNCkXpLL2MJVvD8KDYi0QrEM+g2VyM4h
NOP9xFf7TRDBEsXXGoaJ7RhqbzwWlHLAOV3oHkkpeCmdPEUXou4vWo4cyQvJqdfW
kUGHX+uMly5MJDyiKvvKFg==
-----END PRIVATE KEY-----`;

// Get Firebase access token using Service Account
async function getAccessToken() {
    const jwtHeader = btoa(JSON.stringify({ alg: "RS256", typ: "JWT" }));

    const now = Math.floor(Date.now() / 1000);
    const jwtClaimSet = {
        iss: FIREBASE_CLIENT_EMAIL,
        scope: "https://www.googleapis.com/auth/firebase.messaging",
        aud: "https://oauth2.googleapis.com/token",
        exp: now + 3600,
        iat: now,
    };

    const jwtClaimSetEncoded = btoa(JSON.stringify(jwtClaimSet));
    const signatureInput = `${jwtHeader}.${jwtClaimSetEncoded}`;

    // Import private key
    const privateKey = await crypto.subtle.importKey(
        "pkcs8",
        pemToArrayBuffer(FIREBASE_PRIVATE_KEY),
        {
            name: "RSASSA-PKCS1-v1_5",
            hash: "SHA-256",
        },
        false,
        ["sign"]
    );

    // Sign the JWT
    const signature = await crypto.subtle.sign(
        "RSASSA-PKCS1-v1_5",
        privateKey,
        new TextEncoder().encode(signatureInput)
    );

    const jwtSignature = btoa(String.fromCharCode(...new Uint8Array(signature)))
        .replace(/\+/g, '-')
        .replace(/\//g, '_')
        .replace(/=/g, '');

    const jwt = `${signatureInput}.${jwtSignature}`;

    // Exchange JWT for access token
    const response = await fetch("https://oauth2.googleapis.com/token", {
        method: "POST",
        headers: { "Content-Type": "application/x-www-form-urlencoded" },
        body: `grant_type=urn:ietf:params:oauth:grant-type:jwt-bearer&assertion=${jwt}`,
    });

    const data = await response.json();
    return data.access_token;
}

function pemToArrayBuffer(pem: string): ArrayBuffer {
    const b64 = pem
        .replace(/-----BEGIN PRIVATE KEY-----/, "")
        .replace(/-----END PRIVATE KEY-----/, "")
        .replace(/\s/g, "");
    const binary = atob(b64);
    const bytes = new Uint8Array(binary.length);
    for (let i = 0; i < binary.length; i++) {
        bytes[i] = binary.charCodeAt(i);
    }
    return bytes.buffer;
}

// Send FCM notification
async function sendFCMNotification(
    fcmToken: string,
    title: string,
    body: string,
    relatedId: string, // conversation_id or booking_id
    notificationType: string = 'message' // 'message' or 'booking'
) {
    const accessToken = await getAccessToken();

    // Customize notification data based on type
    const notificationData: any = {
        click_action: "FLUTTER_NOTIFICATION_CLICK",
        type: notificationType,
    };

    let channelId = "chat_messages";

    if (notificationType === 'booking') {
        notificationData.booking_id = relatedId;
        channelId = "booking_notifications";
    } else {
        notificationData.conversation_id = relatedId;
        channelId = "chat_messages";
    }

    const message = {
        message: {
            token: fcmToken,
            notification: {
                title: title,
                body: body,
            },
            data: notificationData,
            android: {
                priority: "high",
                notification: {
                    channel_id: channelId,
                    sound: "default",
                },
            },
        },
    };

    const response = await fetch(
        `https://fcm.googleapis.com/v1/projects/${FIREBASE_PROJECT_ID}/messages:send`,
        {
            method: "POST",
            headers: {
                "Authorization": `Bearer ${accessToken}`,
                "Content-Type": "application/json",
            },
            body: JSON.stringify(message),
        }
    );

    if (!response.ok) {
        const error = await response.text();
        throw new Error(`FCM Error: ${error}`);
    }

    return await response.json();
}

serve(async (req) => {
    // Handle CORS preflight
    if (req.method === 'OPTIONS') {
        return new Response('ok', { headers: corsHeaders })
    }

    try {
        const payload = await req.json()
        console.log('Received payload:', JSON.stringify(payload))

        // Check if this is a Supabase Database Webhook for bookings
        if (payload.table === 'bookings' && payload.type === 'INSERT' && payload.record) {
            console.log('Processing booking webhook from Supabase Database Webhooks')

            const bookingData = payload.record
            const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)

            // Get salon owner's user ID
            const { data: salon } = await supabase
                .from('salons')
                .select('owner_id, name')
                .eq('id', bookingData.salon_id)
                .single()

            if (!salon) {
                console.log('Salon not found:', bookingData.salon_id)
                return new Response(
                    JSON.stringify({ success: false, message: 'Salon not found' }),
                    { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
                )
            }

            // Get salon owner's FCM token
            const { data: owner } = await supabase
                .from('users')
                .select('fcm_token, name')
                .eq('id', salon.owner_id)
                .single()

            if (!owner || !owner.fcm_token) {
                console.log('No FCM token for salon owner:', salon.owner_id)
                return new Response(
                    JSON.stringify({ success: false, message: 'No FCM token for salon owner' }),
                    { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
                )
            }

            // Get customer's name
            const { data: customer } = await supabase
                .from('users')
                .select('name')
                .eq('id', bookingData.customer_id)
                .single()

            const customerName = customer?.name || 'Someone'

            // Format booking date and time
            const bookingDate = new Date(bookingData.booking_date).toLocaleDateString('en-US', {
                day: '2-digit',
                month: 'short',
                year: 'numeric'
            })
            const bookingTime = bookingData.booking_time

            // Send FCM notification
            console.log('Sending booking notification to salon owner:', salon.owner_id)

            const result = await sendFCMNotification(
                owner.fcm_token,
                'New Booking Received! 🎉',
                `${customerName} booked for ${bookingDate} at ${bookingTime}`,
                bookingData.id,
                'booking'
            )

            return new Response(
                JSON.stringify({ success: true, result }),
                { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
            )
        }

        // Determine notification type (for direct calls)
        const notificationType = payload.type || 'message' // 'message' or 'booking'

        if (notificationType === 'booking') {
            // Handle booking notification (direct call format)
            console.log('Processing booking notification (direct call)')

            const fcmToken = payload.fcmToken
            const title = payload.title || 'New Booking Received! 🎉'
            const body = payload.body
            const bookingId = payload.bookingId

            console.log('Sending booking notification:', {
                to: fcmToken.substring(0, 20) + '...',
                title: title,
                body: body,
                bookingId: bookingId
            })

            const result = await sendFCMNotification(
                fcmToken,
                title,
                body,
                bookingId,
                'booking' // notification type
            )

            return new Response(
                JSON.stringify({ success: true, result }),
                { headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
            )
        }

        // Handle message notifications (existing logic)
        let messageData, fcmToken, senderName;

        if (payload.record) {
            // Database Webhook format for messages
            console.log('Processing webhook payload')
            messageData = payload.record

            // Initialize Supabase client with service role to bypass RLS
            const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)

            console.log('Looking up conversation:', messageData.conversation_id)

            // Get conversation details
            const { data: conversation, error: convError } = await supabase
                .from('conversations')
                .select('customer_id, salon_id')
                .eq('id', messageData.conversation_id)
                .single()

            console.log('Conversation lookup result:', { conversation, error: convError })

            if (!conversation || convError) {
                console.log('Conversation not found:', messageData.conversation_id)
                console.log('This might be a new conversation. Skipping notification.')
                return new Response(
                    JSON.stringify({ success: true, message: 'Conversation not found, skipped' }),
                    { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
                )
            }

            // Determine recipient
            let recipientId: string

            if (messageData.sender_id === conversation.customer_id) {
                // Customer sent message -> recipient is salon owner
                // Need to get salon owner's user ID from salons table
                const { data: salon } = await supabase
                    .from('salons')
                    .select('owner_id')
                    .eq('id', conversation.salon_id)
                    .single()

                if (!salon) {
                    console.log('Salon not found:', conversation.salon_id)
                    return new Response(
                        JSON.stringify({ success: false, message: 'Salon not found' }),
                        { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
                    )
                }

                recipientId = salon.owner_id
                console.log('Recipient is salon owner:', recipientId)
            } else {
                // Salon owner sent message -> recipient is customer
                recipientId = conversation.customer_id
                console.log('Recipient is customer:', recipientId)
            }

            // Get recipient's FCM token
            const { data: recipient } = await supabase
                .from('users')
                .select('fcm_token, name')
                .eq('id', recipientId)
                .single()

            if (!recipient || !recipient.fcm_token) {
                console.log('No FCM token for recipient:', recipientId)
                return new Response(
                    JSON.stringify({ success: false, message: 'No FCM token' }),
                    { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
                )
            }

            fcmToken = recipient.fcm_token

            // Get sender's name
            const { data: sender } = await supabase
                .from('users')
                .select('name')
                .eq('id', messageData.sender_id)
                .single()

            senderName = sender?.name || 'Someone'

        } else {
            // Direct call format (legacy)
            fcmToken = payload.fcmToken
            senderName = payload.title
            messageData = {
                message_text: payload.body,
                conversation_id: payload.conversationId
            }
        }

        console.log('Sending FCM notification:', {
            to: fcmToken.substring(0, 20) + '...',
            from: senderName,
            message: messageData.message_text
        })

        const result = await sendFCMNotification(
            fcmToken,
            senderName,
            messageData.message_text,
            messageData.conversation_id,
            'message' // notification type
        )

        return new Response(
            JSON.stringify({ success: true, result }),
            { headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
        )
    } catch (error) {
        console.error('Error:', error)
        return new Response(
            JSON.stringify({ error: error.message }),
            { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 400 },
        )
    }
})
