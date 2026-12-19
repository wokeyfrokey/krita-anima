/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisSetupWizardFacade.h"

#include <QSettings>
#include <QtGlobal>

namespace {
const QString kSetupCompletedKey = QStringLiteral("anima/setupCompleted");
}

KisSetupWizardFacade::KisSetupWizardFacade(QObject *parent)
    : QObject(parent)
{
    QSettings settings;
    m_completed = settings.value(kSetupCompletedKey, false).toBool();
}

bool KisSetupWizardFacade::completed() const { return m_completed; }
void KisSetupWizardFacade::setCompleted(bool done)
{
    if (m_completed != done) {
        m_completed = done;
        QSettings settings;
        settings.setValue(kSetupCompletedKey, m_completed);
        Q_EMIT completedChanged();
    }
}

int KisSetupWizardFacade::currentStep() const { return m_currentStep; }
void KisSetupWizardFacade::setCurrentStep(int step)
{
    const int clamped = qBound(0, step, kTotalSteps - 1);
    if (m_currentStep != clamped) {
        m_currentStep = clamped;
        Q_EMIT currentStepChanged();
    }
}

int KisSetupWizardFacade::totalSteps() const { return kTotalSteps; }

void KisSetupWizardFacade::nextStep()
{
    if (m_currentStep < kTotalSteps - 1) {
        setCurrentStep(m_currentStep + 1);
    } else {
        completeWizard();
    }
}

void KisSetupWizardFacade::prevStep()
{
    if (m_currentStep > 0) {
        setCurrentStep(m_currentStep - 1);
    }
}

void KisSetupWizardFacade::skipWizard()
{
    setCompleted(true);
    Q_EMIT sigSetupSkipped();
}

void KisSetupWizardFacade::completeWizard()
{
    setCompleted(true);
    Q_EMIT sigSetupCompleted();
}

void KisSetupWizardFacade::resetWizard()
{
    setCurrentStep(0);
    setCompleted(false);
}
