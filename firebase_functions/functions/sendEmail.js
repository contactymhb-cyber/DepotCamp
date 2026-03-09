const nodemailer = require("nodemailer");

// Configure email transporter
const transporter = nodemailer.createTransport({
  host: "smtp.ionos.fr",
  port: 465,
  secure: true, // true for 465, false for other ports
  auth: {
    user: "noreply@bymycamp.fr",
    pass: "Bymycampnoreply750254%",
  },
});

const sendEmail = async (to, subject, html) => {
  try {
    // Handle both single recipient (string) and multiple recipients (array)
    const recipients = Array.isArray(to) ? to.join(", ") : to;

    const mailOptions = {
      from: "noreply@bymycamp.fr",
      to: recipients,
      subject: subject,
      html: html,
    };

    const info = await transporter.sendMail(mailOptions);
    console.log("Email sent successfully:", info.messageId);
    return {success: true, messageId: info.messageId};
  } catch (error) {
    console.error("Error sending email:", error);
    return {success: false, error: error.message};
  }
};

module.exports = {
  sendEmail,
};
