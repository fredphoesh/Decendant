#pragma once

#include <QElapsedTimer>
#include <QList>
#include <QObject>
#include <QPointF>
#include <QSize>

#include <functional>

class QQuickWindow;

// Decendant: the tablet's screen for the phone page (/phone), as single JPEGs, and the phone's
// touches back. The picture is drawn small by the render thread (grabToImage), so a grab does
// not hold up the main thread the way QQuickWindow::grabWindow() does.
class PhoneScreen : public QObject {
    Q_OBJECT

public:
    using Reply = std::function<void(const QByteArray& jpeg)>;

    explicit PhoneScreen(QQuickWindow* window, QObject* parent = nullptr);

    // Calls reply once: empty when the window is not on screen (tablet screen off).
    void grab(int width, const Reply& reply);
    // type: 0 press, 1 move, 2 release; position as a fraction of the window.
    void touch(int type, QPointF position);

private:
    void finish(const QByteArray& jpeg);

    QQuickWindow* m_window;
    QList<Reply> m_waiting;      // answered together by the grab under way
    QElapsedTimer m_grabStarted;
    quint64 m_grabId = 0;
    bool m_grabbing = false;
};
