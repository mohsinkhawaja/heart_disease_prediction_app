"""
Email utility for sending transactional emails (OTP, notifications).
Reads SMTP settings from app.core.config.settings.
If SMTP is not configured, logs the message instead of sending.
"""
import smtplib
import logging
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText

from app.core.config import settings

logger = logging.getLogger(__name__)


def _smtp_configured() -> bool:
    return bool(settings.SMTP_HOST and settings.SMTP_USER and settings.SMTP_PASSWORD)


async def send_otp_email(recipient_email: str, full_name: str, otp_code: str) -> bool:
    """
    Send a password-reset OTP to the user.
    Returns True if sent (or logged in dev mode), False on hard failure.
    """
    subject = "Your Password Reset OTP — HeartCare"
    body_html = f"""
    <html><body style="font-family:Arial,sans-serif;color:#333;">
      <h2 style="color:#0A6C74;">HeartCare — Password Reset</h2>
      <p>Hi <strong>{full_name}</strong>,</p>
      <p>Use the following One-Time Password to reset your account password.
         It expires in <strong>10 minutes</strong>.</p>
      <div style="font-size:32px;font-weight:bold;letter-spacing:8px;
                  color:#0A6C74;padding:16px 0;">{otp_code}</div>
      <p>If you did not request this, you can safely ignore this email.</p>
      <hr style="border:none;border-top:1px solid #eee;margin:24px 0;"/>
      <small style="color:#999;">HeartCare — AI-Powered ECG Analysis</small>
    </body></html>
    """
    body_text = (
        f"HeartCare Password Reset\n\n"
        f"Hi {full_name},\n\n"
        f"Your OTP is: {otp_code}\n\n"
        f"It expires in 10 minutes. If you did not request this, ignore this email."
    )

    if not _smtp_configured():
        # Development fallback: log OTP so developers can still test the flow
        logger.info(f"[DEV] OTP for {recipient_email}: {otp_code}  (configure SMTP to send real emails)")
        return True

    return await _send_email(
        to=recipient_email,
        subject=subject,
        body_html=body_html,
        body_text=body_text,
    )


async def send_doctor_approval_email(doctor_email: str, doctor_name: str, approved: bool, reason: str = "") -> bool:
    """Notify a doctor that their account was approved or rejected."""
    if approved:
        subject = "Your Doctor Account Has Been Approved — HeartCare"
        body_html = f"""
        <html><body style="font-family:Arial,sans-serif;color:#333;">
          <h2 style="color:#0A6C74;">Welcome to HeartCare, Dr. {doctor_name}!</h2>
          <p>Your account has been <strong>approved</strong> by our admin team.</p>
          <p>You can now log in and start reviewing patient ECG records.</p>
          <hr style="border:none;border-top:1px solid #eee;margin:24px 0;"/>
          <small style="color:#999;">HeartCare — AI-Powered ECG Analysis</small>
        </body></html>
        """
        body_text = f"Hi Dr. {doctor_name},\n\nYour HeartCare doctor account has been approved. You can now log in.\n"
    else:
        subject = "HeartCare Account Application Update"
        body_html = f"""
        <html><body style="font-family:Arial,sans-serif;color:#333;">
          <h2 style="color:#c0392b;">Account Application Update</h2>
          <p>Hi Dr. {doctor_name},</p>
          <p>Unfortunately your account application was <strong>not approved</strong>.</p>
          {"<p><strong>Reason:</strong> " + reason + "</p>" if reason else ""}
          <p>Please contact support if you believe this is a mistake.</p>
          <hr style="border:none;border-top:1px solid #eee;margin:24px 0;"/>
          <small style="color:#999;">HeartCare — AI-Powered ECG Analysis</small>
        </body></html>
        """
        body_text = (
            f"Hi Dr. {doctor_name},\n\nYour HeartCare account application was not approved."
            + (f"\nReason: {reason}" if reason else "") + "\n"
        )

    if not _smtp_configured():
        logger.info(f"[DEV] Doctor approval email for {doctor_email}: approved={approved}")
        return True

    return await _send_email(to=doctor_email, subject=subject, body_html=body_html, body_text=body_text)


async def _send_email(to: str, subject: str, body_html: str, body_text: str) -> bool:
    try:
        msg = MIMEMultipart("alternative")
        msg["Subject"] = subject
        msg["From"] = f"{settings.EMAILS_FROM_NAME or 'HeartCare'} <{settings.EMAILS_FROM_EMAIL or settings.SMTP_USER}>"
        msg["To"] = to

        msg.attach(MIMEText(body_text, "plain"))
        msg.attach(MIMEText(body_html, "html"))

        port = settings.SMTP_PORT or (587 if settings.SMTP_TLS else 25)

        if settings.SMTP_TLS:
            with smtplib.SMTP(settings.SMTP_HOST, port, timeout=10) as server:
                server.ehlo()
                server.starttls()
                server.login(settings.SMTP_USER, settings.SMTP_PASSWORD)
                server.sendmail(msg["From"], [to], msg.as_string())
        else:
            with smtplib.SMTP(settings.SMTP_HOST, port, timeout=10) as server:
                server.login(settings.SMTP_USER, settings.SMTP_PASSWORD)
                server.sendmail(msg["From"], [to], msg.as_string())

        logger.info(f"Email sent to {to}: {subject}")
        return True
    except Exception as e:
        logger.error(f"Failed to send email to {to}: {e}")
        return False