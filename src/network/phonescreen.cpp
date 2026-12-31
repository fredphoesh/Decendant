#include "network/phonescreen.h"

#include "network/screencaptureservice.h"

#include <QBuffer>
#include <QColor>
#include <QImage>
#include <QPainter>
#include <QPointer>
#include <QQuickItem>
#include <QQuickItemGrabResult>
#include <QQuickWindow>
#include <QThreadPool>

#include <algorithm>
#include <utility>

namespace {
constexpr int kMinWidth = 320;
constexpr int kMaxWidth = 1600;
constexpr int kJpegQuality = 70;
// A window hidden mid-grab never delivers it; the next request then starts afresh.
constexpr qint64 kGrabLostMs = 3000;
}

PhoneScreen::PhoneScreen(QQuickWindow* window, QObject* parent) : QObject(parent), m_window(window) {}

void PhoneScreen::grab(int width, const Reply& reply)
{
    if (!m_window->isExposed() || m_window->width() <= 0) {
        reply({});
        return;
    }
    if (m_grabbing && m_grabStarted.elapsed() > kGrabLostMs)
        finish({});
    m_waiting.append(reply);
    if (m_grabbing)
        return;

    // grabToImage() takes logical pixels: its image is the screen's pixel ratio times larger.
    const double ratio = m_window->effectiveDevicePixelRatio();
    const double pictureWidth = std::min(double(std::clamp(width, kMinWidth, kMaxWidth)),
                                         m_window->width() * ratio) / ratio;
    const QSize size(qRound(pictureWidth), qRound(pictureWidth * m_window->height() / m_window->width()));
    const QSharedPointer<QQuickItemGrabResult> result = m_window->contentItem()->grabToImage(size);
    if (!result) {
        finish({});
        return;
    }
    m_grabbing = true;
    m_grabStarted.start();
    const quint64 grabId = ++m_grabId;
    // The connection holds the result until it is ready, as its owner must.
    connect(result.data(), &QQuickItemGrabResult::ready, this, [this, result, grabId]() {
        const QPointer<PhoneScreen> self(this);
        QThreadPool::globalInstance()->start([self, grabId, image = result->image(), background = m_window->color()]() mutable {
            QByteArray jpeg;
            if (!image.isNull()) {
                // Left on, the ratio makes the painter below draw it that many times too small.
                image.setDevicePixelRatio(1);
                QImage flat(image.size(), QImage::Format_RGB32);
                flat.fill(background);
                QPainter(&flat).drawImage(0, 0, image);
                QBuffer buffer(&jpeg);
                if (!flat.save(&buffer, "JPG", kJpegQuality))
                    jpeg.clear();
            }
            QMetaObject::invokeMethod(qApp, [self, grabId, jpeg]() {
                if (self && self->m_grabbing && self->m_grabId == grabId)
                    self->finish(jpeg);
            }, Qt::QueuedConnection);
        });
    }, Qt::SingleShotConnection);
}

void PhoneScreen::finish(const QByteArray& jpeg)
{
    m_grabbing = false;
    const QList<Reply> waiting = std::exchange(m_waiting, {});
    for (const Reply& reply : waiting)
        reply(jpeg);
}

void PhoneScreen::touch(int type, QPointF position)
{
    ScreenCaptureService::sendTouch(m_window, type, position);
}
