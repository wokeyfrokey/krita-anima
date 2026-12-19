/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_SETUP_WIZARD_FACADE_H
#define KIS_SETUP_WIZARD_FACADE_H

#include <QObject>
#include <QtQml/qqmlregistration.h>

/**
 * @brief QML-facing facade for the v2.0.0 first-run @c SetupWizard.
 *
 * Persists completion state via @c QSettings under @c "anima/setupCompleted"
 * without modifying upstream Krita configuration schemas.
 */
class KisSetupWizardFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(bool completed READ completed WRITE setCompleted NOTIFY completedChanged)
    Q_PROPERTY(int currentStep READ currentStep WRITE setCurrentStep NOTIFY currentStepChanged)
    Q_PROPERTY(int totalSteps READ totalSteps CONSTANT)

public:
    explicit KisSetupWizardFacade(QObject *parent = nullptr);
    ~KisSetupWizardFacade() override = default;

    bool completed() const;
    void setCompleted(bool done);

    int currentStep() const;
    void setCurrentStep(int step);

    int totalSteps() const;

    /** @brief Advances to the next wizard step (clamped to @c totalSteps - 1). */
    Q_INVOKABLE void nextStep();

    /** @brief Returns to the previous wizard step (clamped to @c 0). */
    Q_INVOKABLE void prevStep();

    /** @brief Skips onboarding and marks setup as completed. */
    Q_INVOKABLE void skipWizard();

    /** @brief Completes onboarding and persists @c anima/setupCompleted = true. */
    Q_INVOKABLE void completeWizard();

    /** @brief Re-opens onboarding from Step 0. */
    Q_INVOKABLE void resetWizard();

Q_SIGNALS:
    void completedChanged();
    void currentStepChanged();
    void sigSetupCompleted();
    void sigSetupSkipped();

private:
    static constexpr int kTotalSteps = 4;

    bool m_completed = false;
    int m_currentStep = 0;
};

#endif // KIS_SETUP_WIZARD_FACADE_H
