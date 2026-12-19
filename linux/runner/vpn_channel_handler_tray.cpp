#include "vpn_channel_handler.h"

#include "system_tray.h"

bool VPNChannelHandler::UpdateTrayState(const std::string &status)
{
    if (!system_tray_)
    {
        return true;
    }

    if (status == "connected")
    {
        system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Connected);
        system_tray_->UpdateTooltip("DefyxVPN - Connected");
        system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Disconnect);
    }
    else if (status == "loading" || status == "analyzing")
    {
        system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Connecting);
        system_tray_->UpdateTooltip("DefyxVPN - Connecting ...");
        system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Connecting);
    }
    else if (status == "disconnecting")
    {
        system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Connecting);
        system_tray_->UpdateTooltip("DefyxVPN - Disconnecting ...");
        system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Disconnecting);
    }
    else if (status == "noInternet")
    {
        system_tray_->UpdateIcon(SystemTray::TrayIconStatus::NoInternet);
        system_tray_->UpdateTooltip("DefyxVPN - Error");
        system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Error);
    }
    else if (status == "error" || status == "coreDown")
    {
        system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Failed);
        system_tray_->UpdateTooltip("DefyxVPN - Error");
        system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Error);
    }
    else if (status == "disconnected")
    {
        system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Standby);
        system_tray_->UpdateTooltip("DefyxVPN - Disconnected");
        system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Connect);
    }
    else
    {
        return false;
    }

    return true;
}
